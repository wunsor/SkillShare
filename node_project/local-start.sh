#!/bin/bash

# Change to the directory where the script is located
cd "$(dirname "$0")"

# Configure the oracle instant client env variable
export DYLD_LIBRARY_PATH=/home/laptop3/schoolwork/ubc/repos/oracledb/instantclient_19_29:$DYLD_LIBRARY_PATH
export LD_LIBRARY_PATH=/home/laptop3/schoolwork/ubc/repos/oracledb/instantclient_19_29:$DYLD_LIBRARY_PATH

# Start Node application
exec nodemon server.js
