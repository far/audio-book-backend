#!/bin/bash   

# Project directory                               
PROJECTDIR=/home/far1d/siamgames/aireader
# App instance module
ASGI_MODULE=app.main
# we will communicte using this unix socket                      
SOCKFILE="/tmp/app_aireader.sock"

# the user to run as
USER=far1d
# the group to run as                                            
GROUP=users

# Number of Workers
NUM_WORKERS=3

WORKER_CLASS=uvicorn.workers.UvicornWorker

TIMEOUT=300
GRACEFUL_TIMEOUT=120
ACCESSLOGFILE=log_access.log
ERRORLOGFILE=log_error.log
MAX_REQUESTS=50000
MAX_REQUEST_JITTER=4


# Activate the virtual environment
cd $PROJECTDIR
source .venv/bin/activate

# Create the run directory if it doesn't exist
#RUNDIR=$(dirname $SOCKFILE)
#test -d $RUNDIR || mkdir -p $RUNDIR
#export ELEVENLABS_API_KEY=sk_b891848069e1452cd87d53ef7a095e318af322f359108d12

# Start your Unicorn
# Programs meant to be run under supervisor should not daemonize themselves (do not use --daemon)
exec .venv/bin/gunicorn ${ASGI_MODULE}:app --worker-class $WORKER_CLASS --timeout $TIMEOUT  --bind=unix:$SOCKFILE --log-file ${ERRORLOGFILE} --access-logfile ${ACCESSLOGFILE} --forwarded-allow-ips=*


