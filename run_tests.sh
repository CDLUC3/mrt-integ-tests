#! /bin/bash

# This script will launch tests when running as an ECS Task

source ./ecs-helpers.sh

export label="Run End to End Tests (${INGEST_FILES})"
export statfile="/tmp/end2end.txt"

mkdir -p /tmp/downloads

touch /tmp/downloads/chrome_dowloads_here.txt

task_init

FAIL=0

unset PROXY_PATH
if [[ "$PREVIEW_URL" == "http://ui:8086" ]]
then
  export PREVIEW_URL="http://$(ui_base_ipv6)"
fi
echo "PREVIEW_URL=$PREVIEW_URL"

# Return Code ignores tee 
set -o pipefail
bundle exec rspec /app/spec/test --no-color 2>&1 | tee -a $statfile || FAIL=1
# Restore RC
set +o pipefail

rptfile="$(date +%Y%m%d-%H%M%S).txt"
aws s3 cp $statfile "s3://${S3REPORT_BUCKET}/end2end/${rptfile}"

echo '```' > $statfile.slack
egrep "^(Finished in|[0-9]+ examples,)" $statfile >> $statfile.slack
echo '```' >> $statfile.slack

if [ $FAIL -eq 1 ]
then
  echo "" >> $statfile.slack
  echo '```' >> $statfile.slack
  egrep "\(FAILED -" $statfile | head -5 >> $statfile.slack
  echo '```' >> $statfile.slack
fi
echo "" >> $statfile.slack
echo "- ${baseurl}ops/s3-reports/retrieve?report=end2end%2F${rptfile}" >> $statfile.slack

if [ $FAIL -eq 1 ]
then
  task_fail
else
  task_complete
fi
