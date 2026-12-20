"""
reimport_state.py - MaxPreps previous-season re-import for one state, many seasons, unattended.

For each season (newest first) it:
  1. closes any leftover 'running' batch (so the scraper never resumes the wrong season),
  2. runs maxpreps_scraper_db_v2.py --state ST --season YY-YY (a second pass retries failed teams),
  3. marks the batch completed,
  4. runs EXEC dbo.FinalizeMaxPrepsData @BatchID,
  5. logs batch / raw rows / teams / games inserted to reimport_<ST>_log.csv.

Usage (from python_scripts\\data_import, venv active):
    python reimport_state.py --state ND --from 18-19 --to 04-05
    python reimport_state.py --state ND --seasons 18-19 17-18
    python reimport_state.py --state ND --refinalize 57 58 59 60     (re-run Finalize after new URL mappings)

Name merges, unmatched-URL mappings and dedup are done afterwards (Claude, hs_cleanup.py jobs),
then --refinalize picks up the games the new mappings unlock.
Stop any time with Ctrl+C; the season in progress resumes on the next run.
"""
import argparse, csv, os, subprocess, sys, time
from datetime import datetime
import pyodbc

SERVER = r'McKnights-PC\SQLEXPRESS01'; DATABASE = 'hs_football_database'
CONN = f'DRIVER={{ODBC Driver 17 for SQL Server}};SERVER={SERVER};DATABASE={DATABASE};Trusted_Connection=yes;'
HERE = os.path.dirname(os.path.abspath(__file__))
SCRAPER = os.path.join(HERE, 'maxpreps_scraper_db_v2.py')


def slugs_between(a, b):
    y1, y2 = 2000 + int(a.split('-')[0]), 2000 + int(b.split('-')[0])
    step = -1 if y1 >= y2 else 1
    return [f'{y % 100:02d}-{(y + 1) % 100:02d}' for y in range(y1, y2 + step, step)]


def connect():
    c = pyodbc.connect(CONN, autocommit=True)
    return c, c.cursor()


def running_batches(cur):
    cur.execute("SELECT batch_id, season_slug, batch_name FROM dbo.scraping_batches WHERE status = 'running'")
    return cur.fetchall()


def finalize(cur, batch_id):
    t = time.time()
    cur.execute('EXEC dbo.FinalizeMaxPrepsData @BatchID = ?', batch_id)
    while True:                      # drain every result set / message the procedure produces
        try:
            if not cur.nextset():
                break
        except pyodbc.Error:
            break
    return time.time() - t


def counts(cur, batch_id, season):
    cur.execute("SELECT COUNT(*), COUNT(DISTINCT primary_team_name) FROM dbo.games_raw WHERE batch_id = ?", batch_id)
    raw, teams = cur.fetchone()
    cur.execute("SELECT COUNT(*) FROM dbo.HS_Scores WHERE BatchID = ? AND Season = ?", batch_id, season)
    ins = cur.fetchone()[0]
    cur.execute("SELECT COUNT(*) FROM dbo.team_scraping_status WHERE batch_id = ? AND status = 'failed'", batch_id)
    failed = cur.fetchone()[0]
    return raw, teams, ins, failed


def log(state, row):
    path = os.path.join(HERE, f'reimport_{state}_log.csv')
    new = not os.path.exists(path)
    with open(path, 'a', newline='', encoding='utf-8') as f:
        w = csv.writer(f)
        if new:
            w.writerow(['When', 'State', 'Season', 'BatchID', 'RawRows', 'Teams', 'GamesInserted', 'FailedTeams', 'Note'])
        w.writerow([datetime.now().strftime('%Y-%m-%d %H:%M')] + row)


def run_season(state, slug):
    season = 2000 + int(slug.split('-')[0])
    conn, cur = connect()
    for b, s, name in running_batches(cur):
        if s == slug and f'Re-Import {state} ' in (name or ''):
            print(f'  resuming batch {b} ({name})')
        else:
            print(f'  closing leftover running batch {b} ({name})')
            cur.execute("UPDATE dbo.scraping_batches SET status = 'completed' WHERE batch_id = ?", b)
    conn.close()

    for p in (1, 2):
        print(f'\n=== {state} {slug}: scraper pass {p} ===', flush=True)
        r = subprocess.run([sys.executable, SCRAPER, '--state', state, '--season', slug], cwd=HERE)
        if r.returncode != 0:
            print(f'  scraper exited with code {r.returncode}')

    conn, cur = connect()
    cur.execute("SELECT TOP 1 batch_id FROM dbo.scraping_batches WHERE season_slug = ? AND batch_name LIKE ? ORDER BY batch_id DESC",
                slug, f'%Re-Import {state} %')
    row = cur.fetchone()
    if not row:
        print(f'  no batch found for {state} {slug}; skipped'); log(state, [state, season, None, 0, 0, 0, 0, 'no batch']); return
    batch = row[0]
    cur.execute("UPDATE dbo.scraping_batches SET status = 'completed' WHERE batch_id = ?", batch)
    print(f'  finalizing batch {batch} ...', flush=True)
    secs = finalize(cur, batch)
    raw, teams, ins, failed = counts(cur, batch, season)
    print(f'  {state} {slug}: batch {batch} | raw rows {raw} | teams with games {teams} | games inserted {ins} | failed teams {failed} | finalize {secs:.0f}s')
    log(state, [state, season, batch, raw, teams, ins, failed, ''])
    conn.close()


def main():
    ap = argparse.ArgumentParser(description='MaxPreps previous-season re-import, one state, many seasons.')
    ap.add_argument('--state', required=True)
    ap.add_argument('--from', dest='frm', help='newest season slug, e.g. 18-19')
    ap.add_argument('--to', help='oldest season slug, e.g. 04-05')
    ap.add_argument('--seasons', nargs='*', help='explicit list of slugs')
    ap.add_argument('--refinalize', nargs='*', type=int, help='batch IDs to finalize again (no scraping)')
    a = ap.parse_args()
    state = a.state.upper()

    if a.refinalize:
        conn, cur = connect()
        for b in a.refinalize:
            cur.execute("SELECT season_year FROM dbo.scraping_batches WHERE batch_id = ?", b)
            r = cur.fetchone(); season = r[0] if r else None
            secs = finalize(cur, b)
            raw, teams, ins, failed = counts(cur, b, season)
            print(f'  refinalized batch {b} ({season}): games now {ins} ({secs:.0f}s)')
            log(state, [state, season, b, raw, teams, ins, failed, 'refinalize'])
        conn.close(); return

    slugs = a.seasons or (slugs_between(a.frm, a.to) if a.frm and a.to else None)
    if not slugs:
        sys.exit('give --from/--to, --seasons, or --refinalize')
    print(f'{state}: {len(slugs)} seasons -> {", ".join(slugs)}')
    for slug in slugs:
        run_season(state, slug)
    print(f'\nDone. Log: reimport_{state}_log.csv')


if __name__ == '__main__':
    main()
