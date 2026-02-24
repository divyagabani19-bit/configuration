
#!/bin/bash
PG_HOST="localhost"
PG_PORT=5432
DB_USER="postgres"
DB_NAME="postgres"
BACKUP_DIR="$HOME/Documents/Backups"
BACKUP_DATE="$(date +%Y_%m_%d)"
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_backup_*.sql"



# Define the age threshold in days (e.g., +1 for older than 1 day)
DAYS_OLD="0"  #This for today
FILE_PATTERN="${DB_NAME}_backup_*.sql"
# Use find to locate and delete files older than the specified age
#find "$BACKUP_DIR" -type f -mtime $DAYS_OLD -exec rm -f {} \;

#Use specified extension
#FIND_FILES=$(find "$BACKUP_DIR" -type f -name $FILE_PATTERN  -print)
FIND_FILES=$(find "$BACKUP_DIR" -type f -name $FILE_PATTERN -mtime $DAYS_OLD -print)
# Check if the variable is non-empty (-n) to see if any files were deleted
if [[ -n "$FIND_FILES" ]]; then
    echo "The following files were find:"
    # Print the captured results (each file name will be on a new line)
    echo "$FIND_FILES"
    read -p "Press Enter to continue..."
    #perform restore
    echo restore
    PGPASSWORD="xr@123" psql -U $DB_USER -d $DB_NAME -f $BACKUP_FILE
else
    echo "No files matching"
fi


