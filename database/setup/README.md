# Phase III database setup

## Identifiers (per spec)
- Student: Blaise Byishimo Ngoga (29359), Group I
- PDB name: `i_29359_blaise_retail_db` (pattern: GroupName_StudentID_FirstName_ProjectName_DB; lowercase, <=30 chars)
- Admin user: `blaise_admin` (lab-only password convention: first name)
- Tablespaces: `retail_data` (100M, autoextend 10M, max 1G), `retail_idx` (50M, autoextend 10M, max 500M), `retail_temp` (50M, autoextend 10M, max 500M)
- EM Express HTTPS port: `5559` (55 + last two digits of 29359)

## Before running
1. Connect in SQL Developer as `SYS` **SYSDBA** to the CDB root (`ORCL`).
2. Create folder `C:\Oracle21c\oradata\ORCL\I_29359_BLAISE_RETAIL_DB\` (different from PDBSEED; Oracle service must have write access).
3. Run scripts with **Run Script (F5)**, in order. Do not run on a shared lab server where CDB restart/archive mode changes are restricted.

## Run order
1. `01_create_pdb.sql` — creates PDB with admin user, opens it, saves state.
2. `02_create_user.sql` — confirms/grants `CREATE SESSION` + `DBA` to `blaise_admin` in PDB.
3. `03_tablespaces.sql` — creates data/index/temp tablespaces, sets defaults/quotas, and sets HTTPS port 5559.
4. `04_archive_log.sql` — shows archive log mode + required CDB-scope explanation. ARCHIVELOG change is local-only/manual (shutdown/mount/alter/open) if needed.
5. `05_verify.sql` — spools verification to `screenshots/phase3_verification.txt`.

## Evidence captured (screenshots/)
- `01_pdb_creation.png`: the PDB shown open and read/write.
- `02_admin_connection.png`: SQL Developer connection as `blaise_admin` to the PDB; run `SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username FROM dual;`
- `03_tablespaces.png`: `RETAIL_DATA`, `RETAIL_IDX`, and `RETAIL_TEMP` with their file names, sizes, autoextend settings, and maximum sizes.
- `03_verification.png`: output of `05_verify.sql` showing PDB open, user defaults, tablespace sizes/autoextend/max, archive mode, HTTPS port.
- `05_EOM.png`: EM Express `https://localhost:5559/em` (or SQL Developer DBA panel) showing PDB/user/tablespaces.
- Keep PDB name, username, and date/time visible. No passwords, no other student's evidence.
