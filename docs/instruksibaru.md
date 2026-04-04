Cek dulu status deployment terakhir untuk tahu gagalnya di mana:
aws deploy list-deployments \
  --application-name my-cicd-app \
  --deployment-group-name my-cicd-group \
  --query 'deployments[0]' \
  --output text

Lalu cek detail errornya:

aws deploy get-deployment \
  --deployment-id <DEPLOYMENT_ID> \
  --query 'deploymentInfo.{status:status,error:errorInformation,overview:deploymentOverview}' \
  --output json


Dan cek instance mana yang gagal:
aws deploy list-deployment-instances \
  --deployment-id <DEPLOYMENT_ID> \
  --output json

Cek dulu apakah instance Blue yang ada sekarang punya agent running:

# Ambil IP instance dari ASG Blue
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names cicd-asg-blue \
  --query 'AutoScalingGroups[0].Instances[*].InstanceId' \
  --output text

ssh -i cicd-keypair.pem ubuntu@<PUBLIC_IP> \
  "sudo systemctl status codedeploy-agent"

  