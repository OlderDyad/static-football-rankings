"""
compute_connectivity.py - how well each team-season's rating is pinned down by its schedule.

For every season it builds the game network (same games the ratings use), finds the main
connected network, and estimates each team's rating uncertainty (+/- points): the standard
error of a least-squares rating with ~15 points of noise per game margin (graph Laplacian,
random-projection estimate, 64 solves per season; about 1 minute for all seasons).

Writes dbo.HS_TeamSeason_Connectivity (rebuilt each run):
  Season, Team, Games, Comp_Size, Connected (0 = no games linking the team to the season's main network),
  SE (+/- points, NULL when not connected), Non_Varsity (JV/Frosh/Reserves names),
  Combined_Rating (week 52), Adjusted_Rating (rating pulled toward the season average in proportion
  to its uncertainty: mean + (CR - mean) * tau^2 / (tau^2 + SE^2)), Eligible, Reason.
and docs/data/ineligible/ineligible-teams.json for the Ineligible Teams page.

Lists (all-time, decade, state teams) rank by Adjusted_Rating and skip Eligible = 0.
Run after the ratings recalc, before generate_site_data.py / generate_global_data.py
(run_update_cycle.ps1 does this).
"""
import os, re, json, time, collections
from datetime import datetime
import numpy as np, pyodbc
import scipy.sparse as sp, scipy.sparse.linalg as sla
from scipy.sparse.csgraph import connected_components

SERVER = r'McKnights-PC\SQLEXPRESS01'; DATABASE = 'hs_football_database'
DOCS_ROOT = r"C:\Users\demck\OneDrive\Football_2024\static-football-rankings\docs\data"
SIGMA = 15.0      # typical error of one game margin (points)
K = 64            # random projections per season
MIN_TAU2 = 25.0
LIST_MIN_CR = 30.0   # ineligible page lists teams rated at least this high
REGIONAL_MIN = 30   # a separate group this large is a regional network (eligible), smaller ones are not connected
LEVEL_SE = 10.0     # extra +/- for a regional network: its level against the rest of the country is not measured
NONVARSITY = re.compile(r"\bJV\b|Junior Varsity|Frosh|Freshm|Reserves?\b|\bB Team\b|Sophomore|Bobkittens", re.I)

GAMES_SQL = """
SELECT s.Season, RTRIM(s.Home), RTRIM(s.Visitor)
FROM dbo.HS_Scores s
WHERE s.Home_Score IS NOT NULL AND s.Visitor_Score IS NOT NULL AND s.Home IS NOT NULL AND s.Visitor IS NOT NULL
  AND (s.Forfeit = 0 OR (s.Forfeit IS NULL AND NOT (s.Season > 1949 AND (
        (s.Home_Score = 1 AND s.Visitor_Score = 0) OR (s.Home_Score = 0 AND s.Visitor_Score = 1) OR
        (s.Home_Score = 2 AND s.Visitor_Score = 0) OR (s.Home_Score = 0 AND s.Visitor_Score = 2)))))
"""
RATINGS_SQL = "SELECT Season, RTRIM(Home), Combined_Rating FROM dbo.HS_Rankings WHERE Week = 52 AND Combined_Rating IS NOT NULL"

DDL = """
IF OBJECT_ID('dbo.HS_TeamSeason_Connectivity') IS NULL
CREATE TABLE dbo.HS_TeamSeason_Connectivity (
    Season int NOT NULL, Team nvarchar(150) NOT NULL, Games int NOT NULL, Comp_Size int NOT NULL,
    Connected bit NOT NULL, SE float NULL, Non_Varsity bit NOT NULL,
    Combined_Rating float NULL, Adjusted_Rating float NULL, Eligible bit NOT NULL, Reason varchar(40) NULL,
    Updated datetime2(0) NOT NULL CONSTRAINT DF_HSTSC_Updated DEFAULT SYSDATETIME(),
    CONSTRAINT PK_HS_TeamSeason_Connectivity PRIMARY KEY (Season, Team))
"""

def component_se(B, L, members, rows, rng):
    """+/- for the teams of one connected group, measured against the group's own average."""
    Bm = B[rows][:, members]
    Lm = L[members][:, members].tocsc()
    Q = rng.choice([-1.0, 1.0], size=(K, Bm.shape[0])) / np.sqrt(K)
    R = np.asarray((Q @ Bm).T)
    sel = np.arange(1, len(members))
    lu = sla.splu(Lm[sel][:, sel])
    Y = np.zeros((len(members), K)); Y[sel] = lu.solve(R[sel]); Y -= Y.mean(axis=0)
    return SIGMA * np.sqrt((Y ** 2).sum(axis=1))

def season_se(edges, rng):
    """Returns {team: (games, group_size, network, se)}; network is Main, Regional or Isolated."""
    nodes = sorted({t for e in edges for t in e}); ix = {t: i for i, t in enumerate(nodes)}; n = len(nodes)
    ed = [(ix[h], ix[v]) for h, v in edges if h != v]
    games = collections.Counter(t for e in edges for t in e)
    if not ed:
        return {t: (games[t], 1, 'Isolated', None) for t in nodes}
    a = np.array([x for x, _ in ed]); b = np.array([y for _, y in ed]); m = len(ed)
    B = sp.csr_matrix((np.r_[np.ones(m), -np.ones(m)], (np.r_[np.arange(m), np.arange(m)], np.r_[a, b])), shape=(m, n))
    L = (B.T @ B).tocsr()
    _, lab = connected_components(L, directed=False)
    sizes = np.bincount(lab); main = sizes.argmax()
    se = np.full(n, np.nan); net = np.array(['Isolated'] * n, dtype=object)
    for c in np.where((sizes >= REGIONAL_MIN) | (np.arange(len(sizes)) == main))[0]:
        members = np.where(lab == c)[0]
        if len(members) < 3: continue
        rows = np.where(lab[a] == c)[0]
        v = component_se(B, L, members, rows, rng)
        if c == main:
            se[members] = v; net[members] = 'Main'
        else:
            se[members] = np.sqrt(v ** 2 + LEVEL_SE ** 2); net[members] = 'Regional'
    return {t: (games[t], int(sizes[lab[i]]), net[i], None if net[i] == 'Isolated' else float(se[i])) for t, i in ix.items()}

def main():
    t0 = time.time()
    conn = pyodbc.connect(f'DRIVER={{ODBC Driver 17 for SQL Server}};SERVER={SERVER};DATABASE={DATABASE};Trusted_Connection=yes;')
    cur = conn.cursor()
    print('Reading games...', flush=True)
    by_season = collections.defaultdict(list)
    cur.execute(GAMES_SQL)
    while True:
        rows = cur.fetchmany(200000)
        if not rows: break
        for s, h, v in rows: by_season[s].append((h, v))
    print('Reading week-52 ratings...', flush=True)
    cr = {}
    cur.execute(RATINGS_SQL)
    for s, t, c in cur.fetchall(): cr[(s, t)] = float(c)
    rng = np.random.default_rng(20261217)
    out = []
    for s in sorted(by_season):
        res = season_se(by_season[s], rng)
        crs = [cr[(s, t)] for t in res if (s, t) in cr]
        ses = [v[3] for v in res.values() if v[2] == 'Main' and v[3] is not None]
        mean = float(np.mean(crs)) if crs else 0.0
        sd2 = float(np.var(crs)) if len(crs) > 1 else 0.0
        tau2 = max(sd2 - (float(np.median(ses)) ** 2 if ses else 0.0), MIN_TAU2)
        for t, (g, comp, network, se) in res.items():
            c = cr.get((s, t))
            adj = None if (c is None or se is None) else mean + (c - mean) * tau2 / (tau2 + se * se)
            nv = bool(NONVARSITY.search(t))
            reason = 'Not connected' if network == 'Isolated' else ('Non-varsity' if nv else None)
            out.append((s, t[:150], g, comp, network == 'Main', se, nv, c, adj, reason is None, reason, network))
        if s % 10 == 0: print(f'  {s}: {len(res):,} teams', flush=True)
    print(f'Computed {len(out):,} team-seasons in {time.time()-t0:.0f}s; writing table...', flush=True)
    cur.execute(DDL)
    cur.execute("IF COL_LENGTH('dbo.HS_TeamSeason_Connectivity', 'Network') IS NULL ALTER TABLE dbo.HS_TeamSeason_Connectivity ADD Network varchar(10) NULL")
    cur.execute('TRUNCATE TABLE dbo.HS_TeamSeason_Connectivity'); conn.commit()
    cur.fast_executemany = True
    ins = ('INSERT INTO dbo.HS_TeamSeason_Connectivity (Season, Team, Games, Comp_Size, Connected, SE, Non_Varsity, '
           'Combined_Rating, Adjusted_Rating, Eligible, Reason, Network) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)')
    seen = set(); rows = []
    for r in out:
        k = (r[0], r[1].lower())
        if k in seen: continue      # case-only duplicates collide on the primary key
        seen.add(k); rows.append(r)
    for i in range(0, len(rows), 50000):
        cur.executemany(ins, rows[i:i + 50000]); conn.commit()
    print(f'  table rows: {len(rows):,}', flush=True)
    # Ineligible page data: teams rated high enough to matter
    inel = [r for r in rows if not r[9] and r[7] is not None and r[7] >= LIST_MIN_CR]
    inel.sort(key=lambda r: -r[7])
    items = [{"rank": i + 1, "team": r[1], "season": r[0], "combined": round(r[7], 2), "games": r[2],
              "reason": r[10], "group_size": r[3]} for i, r in enumerate(inel)]
    summary = collections.Counter(r[10] for r in rows if not r[9])
    grp = collections.defaultdict(lambda: [0, collections.Counter(), []])
    for r in rows:
        if r[11] == 'Regional':
            g = grp[(r[0], r[3])]; g[0] += 1; g[1][r[1][-3:-1]] += 1
            if r[7] is not None: g[2].append(r[7])
    regional = [{"season": s_, "teams": v[0], "states": ", ".join(f"{k} {n}" for k, n in v[1].most_common(4)),
                 "avg_combined": round(sum(v[2]) / len(v[2]), 1) if v[2] else None}
                for (s_, _), v in sorted(grp.items(), key=lambda kv: (-kv[0][0], -kv[1][0]))]
    data = {"metadata": {"timestamp": datetime.now().isoformat(), "type": "ineligible-teams",
                         "totalItems": len(items), "minCombined": LIST_MIN_CR,
                         "counts": {"not_connected": summary.get('Not connected', 0), "non_varsity": summary.get('Non-varsity', 0),
                                    "team_seasons": len(rows), "regional": sum(1 for r in rows if r[11] == 'Regional')},
                         "regionalMin": REGIONAL_MIN, "levelSE": LEVEL_SE,
                         "sigma": SIGMA},
            "items": items, "regionalGroups": regional}
    od = os.path.join(DOCS_ROOT, 'ineligible'); os.makedirs(od, exist_ok=True)
    with open(os.path.join(od, 'ineligible-teams.json'), 'w', encoding='utf-8') as f: json.dump(data, f)
    print(f'Ineligible page: {len(items):,} team-seasons (rated {LIST_MIN_CR}+). Done in {time.time()-t0:.0f}s.')
    conn.close()

if __name__ == '__main__':
    main()
