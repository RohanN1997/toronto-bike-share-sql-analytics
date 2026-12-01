# Setup
1. Create a MySQL 8 database (for example bike_share), select it, and run sql/00_schema.sql.
2. Install Python dependencies: pip install -r requirements.txt.
3. Set MYSQL_USER, MYSQL_PASSWORD, MYSQL_DATABASE and optionally MYSQL_HOST and GBFS_BASE in your local environment. Never commit credentials.
4. Run python scripts/collect.py. Repeat periodically to accumulate history. Verify the public feed endpoint and schema if collection fails.
5. Execute SQL files 01–09 in MySQL Workbench. Configure MySQL named time zones for the hourly query.
6. Export measured results to results/. Historical queries require multiple captures.
Status: implementation draft; collector and queries have not been tested against live MySQL or the public endpoint.
