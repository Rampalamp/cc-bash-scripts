# @description Printf out to console with a date prefix.
# @example
#   log "My" "Line" "To" "Print" -- OUTPUT : [DATETIME] My Line To Print
log() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}


# @description Printf out to console with a date and error prefix.
# @example
#   log_error "My" "Line" "To" "Print" -- OUTPUT : [DATETIME] [ERROR] My Line To Print
log_error() {
    printf '[%s] [ERROR] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2
}

LOG_FILE="$HOME/logging_default.log"
# @description Printf out TO FILE (tf) with a date prefix.
#   Default log path declaration : LOG_FILE="$HOME/logging_default.log"
#   Set LOG_FILE in executable to change destination.
# @example
#   LOG_FILE="/MyNewPath/myLog.log"
#   log "My" "Line" "To" "Print" -- OUTPUT TO LOG_FILE : [DATETIME] My Line To Print
logtf() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >> "$LOG_FILE"
}

# @description Printf out TO FILE (tf) with a date and error prefix.
#   Default log path declaration : LOG_FILE="$HOME/logging_default.log"
#   Set LOG_FILE in executable to change destination.
# @example
#   LOG_FILE="/MyNewPath/myLog.log"
#   log "My" "Line" "To" "Print" -- OUTPUT TO LOG_FILE : [DATETIME] My Line To Print
logtf_error() {
    printf '[%s] [ERROR] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2 >> "$LOG_FILE"
}