#!/bin/bash

# ===== CONFIGURATION =====
DB_NAME="ecom_project"
DB_USER="postgres"
DB_HOST="localhost"
BACKUP_BASE="/home/xrstudio/backups/postgresql"
DATE=$(date +%F)
DAY_OF_WEEK=$(date +%u)   # 1-7 (Mon-Sun)
DAY_OF_MONTH=$(date +%d)


# ===== DAILY BACKUP =====
BACKUP_FILE="$BACKUP_BASE/daily/${DB_NAME}_$DATE.sql"
/usr/bin/pg_dump -U "$DB_USER" -h "$DB_HOST" "$DB_NAME"  > "$BACKUP_FILE"

if [ $? -eq 0 ]; then
  echo "Daily Backup successful: $BACKUP_FILE"
else
  echo "Daily Backup failed"
  rm "$BACKUP_FILE" # Clean up failed backup file
fi

# Delete daily backups older than 7 days
/usr/bin/find "$BACKUP_BASE/daily" -type f -name "*.sql" -mtime +7 -delete

# ===== WEEKLY BACKUP (Monday) =====
BACKUP_FILE="$BACKUP_BASE/weekly/${DB_NAME}_$DATE.sql"
if [ "$DAY_OF_WEEK" -eq 1 ]; then
    /usr/bin/pg_dump -U "$DB_USER" -h "$DB_HOST" "$DB_NAME"  > "$BACKUP_FILE"
	
	if [ $? -eq 0 ]; then
  		echo "Daily Backup successful: $BACKUP_FILE"
	else
		echo "Daily Backup failed"
		rm "$BACKUP_FILE" # Clean up failed backup file
	fi
    # Keep 4 weeks
    /usr/bin/find "$BACKUP_BASE/weekly" -type f -name "*.sql" -mtime +28 -delete
fi

# ===== MONTHLY BACKUP (1st day) =====
BACKUP_FILE="$BACKUP_BASE/monthly/${DB_NAME}_$DATE.sql"
if [ "$DAY_OF_MONTH" -eq 01 ]; then
    /usr/bin/pg_dump -U "$DB_USER" -h "$DB_HOST" "$DB_NAME"  > "$BACKUP_FILE"
	if [ $? -eq 0 ]; then
  		echo "Daily Backup successful: $BACKUP_FILE"
	else
		echo "Daily Backup failed"
		rm "$BACKUP_FILE" # Clean up failed backup file
	fi
    # Keep 6 months
    /usr/bin/find "$BACKUP_BASE/monthly" -type f -name "*.sql" -mtime +180 -delete
fi
