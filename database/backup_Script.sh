#!/bin/bash
PG_HOST="localhost"
PG_PORT=5432
DB_USER="postgres"
DB_NAME="ecom_project"

# Here $HOME = root user directory(~/ OR /home/username/) &&&& postgres user (/var/lib/postgresql/)

#BACKUP_DIR="$HOME/backups/postgresql"
#Run as postgres user
#BACKUP_DIR="/home/xrstudio/backups/postgresql"
# Run as xrstudio user
BACKUP_DIR="/home/xrstudio/Divya_work/MyProjects/Backups"
BACKUP_DATE="$(date +%Y_%m_%d)"
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_backup_${BACKUP_DATE}.sql"

# Ensure the backup directory exists
mkdir -p "$BACKUP_DIR"

# Run pg_dump
# The -w/--no-password flag ensures it won't prompt, forcing use of .pgpass or environment variables
#Without .pgpass file
#PGPASSWORD="xr@123" pg_dump -h $PG_HOST -p $PG_PORT -U "$DB_USER" -F plain "$DB_NAME" > "$BACKUP_FILE"

#Use ~/.pgpass for Password
pg_dump -h $PG_HOST -p $PG_PORT -U "$DB_USER" -F plain  "$DB_NAME" > "$BACKUP_FILE"

if [ $? -eq 0 ]; then
  echo "Backup successful: $BACKUP_FILE"
else
  echo "Backup failed"
  rm "$BACKUP_FILE" # Clean up failed backup file
fi



# Define the age threshold in days (e.g., -mtime 0 → modified within last 24 hours	-mtime +0 → modified before last 24 hours  -mtime +1 → older than 2 days (48+ hours approx)
DAYS_OLD="+7"
FILE_PATTERN="*.sql"
# Use find to locate and delete files older than the specified age
#find "$BACKUP_DIR" -type f -mtime $DAYS_OLD -exec rm -f {} \;

#Use specified extension
DELETED_FILES=$(find "$BACKUP_DIR" -type f -name $FILE_PATTERN -mtime $DAYS_OLD -print -delete)

# Check if the variable is non-empty (-n) to see if any files were deleted
if [[ -n "$DELETED_FILES" ]]; then
    echo "The following files were removed:"
    # Print the captured results (each file name will be on a new line)
    echo "$DELETED_FILES"
    # Add any other actions here to perform after deletion
else
    echo "No backup files older than $DAYS_OLD"
fi

