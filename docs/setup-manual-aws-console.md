# Setup Manual via AWS Console
## Blue/Green Deployment + ASG + ALB + CodeDeploy

Dokumen ini menjelaskan cara membuat ulang seluruh infrastruktur dari `setup.sh`
menggunakan AWS Management Console, tanpa CLI.

---

## Nilai Referensi (dari setup.sh)

| Parameter | Nilai |
|---|---|
| Region | `us-east-1` |
| App Name | `my-cicd-app` |
| Deployment Group | `my-cicd-group` |
| Security Group | `cicd-sg` |
| Key Pair | `cicd-keypair` |
| ALB | `cicd-alb` |
| Target Group | `cicd-tg` |
| Launch Template | `cicd-launch-template` |
| ASG (Blue) | `cicd-asg-blue` |
| Instance Type | `t2.micro` |
| AMI | `ami-0c7217cdde317cfec` (Ubuntu 22.04, us-east-1) |
| IAM Role | `LabRole` |
| Instance Profile | `LabInstanceProfile` |

---

## STEP 1 — S3 Bucket

1. Buka **S3** → klik **Create bucket**
2. Bucket name: `cicd-artifacts-<ACCOUNT_ID>` (ganti dengan Account ID kamu)
3. Region: `us-east-1`
4. Di bagian **Block Public Access**: centang semua (block all)
5. Klik **Create bucket**

---

## STEP 2 — Key Pair

1. Buka **EC2** → sidebar **Network & Security** → **Key Pairs**
2. Klik **Create key pair**
3. Name: `cicd-keypair`
4. Key pair type: `RSA`
5. Private key format: `.pem`
6. Klik **Create key pair** → file `.pem` otomatis terdownload
7. Simpan file ini, tidak bisa didownload ulang

---

## STEP 3 — Security Group

1. Buka **EC2** → sidebar **Network & Security** → **Security Groups**
2. Klik **Create security group**
3. Name: `cicd-sg`
4. Description: `CI/CD Blue/Green pipeline`
5. VPC: pilih **Default VPC**
6. **Inbound rules** → Add rule:
   - Type: `SSH`, Port: `22`, Source: `0.0.0.0/0`
   - Type: `HTTP`, Port: `80`, Source: `0.0.0.0/0`
7. Klik **Create security group**

---

## STEP 4 — Target Group

1. Buka **EC2** → sidebar **Load Balancing** → **Target Groups**
2. Klik **Create target group**
3. Target type: `Instances`
4. Name: `cicd-tg`
5. Protocol: `HTTP`, Port: `80`
6. VPC: Default VPC
7. **Health checks**:
   - Protocol: `HTTP`
   - Path: `/`
   - Interval: `15`
   - Timeout: `5`
   - Healthy threshold: `2`
   - Unhealthy threshold: `3`
8. Klik **Next** → **Create target group** (belum perlu register target)

---

## STEP 5 — Application Load Balancer

1. Buka **EC2** → sidebar **Load Balancing** → **Load Balancers**
2. Klik **Create load balancer** → pilih **Application Load Balancer**
3. Name: `cicd-alb`
4. Scheme: `Internet-facing`
5. IP address type: `IPv4`
6. **Network mapping**: pilih Default VPC, centang **semua Availability Zone**
7. **Security groups**: pilih `cicd-sg`
8. **Listeners and routing**:
   - Protocol: `HTTP`, Port: `80`
   - Default action: Forward to `cicd-tg`
9. Klik **Create load balancer**
10. Catat **DNS name** ALB (dipakai untuk akses aplikasi)

---

## STEP 6 — Launch Template

1. Buka **EC2** → sidebar **Instances** → **Launch Templates**
2. Klik **Create launch template**
3. Name: `cicd-launch-template`
4. **AMI**: cari `ami-0c7217cdde317cfec` (Ubuntu 22.04 LTS)
5. **Instance type**: `t2.micro`
6. **Key pair**: `cicd-keypair`
7. **Security groups**: `cicd-sg`
8. **Advanced details**:
   - IAM instance profile: `LabInstanceProfile`
   - User data: paste script berikut

```bash
#!/bin/bash
set -e
apt-get update -y
apt-get install -y nginx ruby wget curl

systemctl enable nginx
systemctl start nginx

mkdir -p /var/www/html
cat > /var/www/html/index.html << 'HTML'
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8"><title>Server Ready</title>
  <style>
    body{font-family:sans-serif;display:flex;justify-content:center;
    align-items:center;height:100vh;margin:0;background:#f0f4f8;}
    .card{background:white;padding:2rem 3rem;border-radius:12px;
    box-shadow:0 4px 20px rgba(0,0,0,.1);text-align:center;}
    h1{color:#166534;}
    .badge{background:#dcfce7;color:#166534;padding:4px 14px;
    border-radius:999px;font-size:.85rem;font-weight:600;}
  </style>
</head>
<body><div class="card">
  <p class="badge">EC2 + nginx Ready</p>
  <h1>Server Siap!</h1>
  <p>Menunggu deployment dari GitHub Actions...</p>
</div></body></html>
HTML

if id "www-data" &>/dev/null; then NGINX_USER="www-data"
elif id "nginx" &>/dev/null; then NGINX_USER="nginx"
else NGINX_USER="root"; fi
chown -R $NGINX_USER:$NGINX_USER /var/www/html/
chmod -R 644 /var/www/html/

REGION=$(curl -s http://169.254.169.254/latest/meta-data/placement/region)
cd /tmp
wget -q "https://aws-codedeploy-${REGION}.s3.${REGION}.amazonaws.com/latest/install" \
  -O codedeploy-install
chmod +x ./codedeploy-install
./codedeploy-install auto
systemctl enable codedeploy-agent
systemctl start codedeploy-agent
```

9. Klik **Create launch template**

---

## STEP 7 — Auto Scaling Group (Blue Fleet)

1. Buka **EC2** → sidebar **Auto Scaling** → **Auto Scaling Groups**
2. Klik **Create Auto Scaling group**
3. Name: `cicd-asg-blue`
4. Launch template: `cicd-launch-template` → versi `Latest`
5. Klik **Next**
6. **Network**: Default VPC, pilih **salah satu subnet** (misal `us-east-1a`)
7. Klik **Next**
8. **Load balancing**: pilih **Attach to an existing load balancer**
   - Pilih `cicd-tg`
9. **Health checks**: centang **ELB**, grace period `120`
10. Klik **Next**
11. **Group size**:
    - Desired: `1`
    - Minimum: `1`
    - Maximum: `2`
12. Klik **Next** → **Next** → **Tags**:
    - `Name` = `cicd-instance` (PropagateAtLaunch: yes)
    - `Environment` = `Production`
    - `Project` = `cicd-demo`
13. Klik **Create Auto Scaling group**

> Tunggu ~3 menit sampai instance status check passed sebelum lanjut ke CodeDeploy.

---

## STEP 8 — CodeDeploy Application

1. Buka **CodeDeploy** → **Applications**
2. Klik **Create application**
3. Application name: `my-cicd-app`
4. Compute platform: `EC2/On-premises`
5. Klik **Create application**

---

## STEP 9 — CodeDeploy Deployment Group

1. Di halaman aplikasi `my-cicd-app`, klik **Create deployment group**
2. Deployment group name: `my-cicd-group`
3. Service role: `arn:aws:iam::<ACCOUNT_ID>:role/LabRole`
4. **Deployment type**: `Blue/green`
5. **Environment configuration**:
   - Pilih **Automatically copy Amazon EC2 Auto Scaling group**
   - Pilih `cicd-asg-blue`
6. **Deployment settings**:
   - Deployment config: `CodeDeployDefault.AllAtOnce`
7. **Load balancer**:
   - Centang **Enable load balancing**
   - Target group: `cicd-tg`
8. **Blue/Green deployment configuration**:
   - Reroute traffic: `Reroute traffic immediately`
   - Original instances: `Keep the original instances running` → `5` minutes
9. Klik **Create deployment group**

---

## STEP 10 — GitHub Secrets

Buka repo GitHub → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**

Tambahkan 7 secrets berikut:

| Secret Name | Nilai |
|---|---|
| `AWS_ACCESS_KEY_ID` | Dari Learner Lab → AWS Details |
| `AWS_SECRET_ACCESS_KEY` | Dari Learner Lab → AWS Details |
| `AWS_SESSION_TOKEN` | Dari Learner Lab → AWS Details |
| `AWS_REGION` | `us-east-1` |
| `S3_BUCKET` | `cicd-artifacts-<ACCOUNT_ID>` |
| `CODEDEPLOY_APP` | `my-cicd-app` |
| `CODEDEPLOY_GROUP` | `my-cicd-group` |

> Credentials Learner Lab expire ~4 jam. Update 3 secrets AWS (`KEY_ID`, `SECRET`, `TOKEN`) setiap sesi baru.

---

## Cara Kerja Saat Deploy

```
Push ke main
    │
    ▼
GitHub Actions
    │  zip artifact → upload ke S3
    │  aws deploy create-deployment
    ▼
CodeDeploy
    │  Clone ASG Blue → buat ASG Green baru
    │  Install app di semua instance Green
    │  Health check passed
    │  ALB traffic → Green
    │  Blue tetap hidup 5 menit (siap rollback)
    ▼
Done ✅
```

---

## Akses Aplikasi

Setelah setup selesai, akses via DNS ALB:

```
http://<ALB-DNS-NAME>
```

DNS ALB bisa dilihat di: **EC2** → **Load Balancers** → `cicd-alb` → kolom **DNS name**



selamat
