#!/usr/bin/env bash
USE_PERF=${1:-1}
NTIMES=${2:-20}
source "$(dirname "$0")/../config.env"   # same JDK as the CLBG Java programs (JAVA_PATH = .../bin/java)
ONLINE_CPUS=$(getconf _NPROCESSORS_ONLN)
CORES_PREFIX=""
[ "$ONLINE_CPUS" -eq 1 ] && CORES_PREFIX="single-"
STAMP=$(date +'%d-%m-%Y-%H:%M:%S')
OUTPUT_FILE="${CORES_PREFIX}dacapo-measurements-perf-$USE_PERF-$STAMP.csv"
MEASUREMENTS_FILE="dacapo-measurements-$STAMP.csv"
echo "Writing benchmarks/$OUTPUT_FILE ($ONLINE_CPUS CPUs online, USE_PERF=$USE_PERF)"
cd ..

# Compile sensors which will be used to calculate cool temperature
cd RAPL || exit
gcc -shared -o sensors.so sensors.c
cd ..

# Update the temperature value
cd Utils
sudo python3 temperatureUpdate.py

cd ..


echo "Language,Program,PowerLimit,PSys,Package,Core,GPU,DRAM,Time(ms),User Time,System Time,Cache References,Cache Misses,Temperature,Memory,Perf,System AC Energy" > "./benchmarks/$OUTPUT_FILE"

programs_dacapo=("avrora" "batik" "biojava" "eclipse" "fop" "graphchi" "h2" "jme" "jython" "kafka" "luindex" "lusearch" "pmd" "spring" "sunflow" "tomcat" "tradebeans" "tradesoap" "xalan" "zxing")

for limit in -1 10 15 25; do
    pwd
    cd Utils/
    sudo python3 raplCapUpdate.py "$limit" $USE_PERF $MEASUREMENTS_FILE ../RAPL/main.c
    cd ..

    # Make RAPL lib
    cd RAPL/ || exit
    sudo make
    cd ../benchmarks
    
    # Run each Dacapo program and append results to the final CSV file
    for program in "${programs_dacapo[@]}"; do
        cd dacapo || exit
        sudo ../../RAPL/main "sudo $JAVA_PATH -jar dacapo-23.11-MR2-chopin.jar $program" dacapo "$program" "$NTIMES"        
	file=$MEASUREMENTS_FILE
        sudo tail -n +2 $MEASUREMENTS_FILE >> ../"$OUTPUT_FILE"
        cd ..
    done
    cd ..
done

cd RAPL/ || exit
sudo make clean
cd ..
