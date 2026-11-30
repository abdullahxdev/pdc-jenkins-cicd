#!/bin/bash
# EC2 bootstrap for PDC Lab Assignment 3 (Muhammad Abdullah, FA23-BCS-109)
# Installs Java 21, Jenkins LTS, gcc and git on Ubuntu and creates the pipeline job.
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
REPO_RAW=https://raw.githubusercontent.com/abdullahxdev/pdc-jenkins-cicd/main/setup

apt-get update -y
apt-get install -y fontconfig openjdk-21-jre-headless gcc git curl

mkdir -p /etc/apt/keyrings
curl -fsSL -o /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list
apt-get update -y
apt-get install -y jenkins

# pipeline job (loads once the setup wizard has installed the Git, GitHub and Pipeline plugins)
mkdir -p /var/lib/jenkins/jobs/pdc-jenkins-cicd /var/lib/jenkins/init.groovy.d
curl -fsSL -o /var/lib/jenkins/jobs/pdc-jenkins-cicd/config.xml "$REPO_RAW/job-config.xml"
# runs the first build after a restart, so the GitHub hook trigger has a build to compare against
cat > /var/lib/jenkins/init.groovy.d/first-build.groovy <<'GROOVY'
import jenkins.model.Jenkins
def job = Jenkins.get().getItemByFullName("pdc-jenkins-cicd")
println("FIRST-BUILD job=" + job)
if (job != null && job.getLastBuild() == null) { job.scheduleBuild2(0) }
GROOVY
chown -R jenkins:jenkins /var/lib/jenkins
systemctl enable --now jenkins
touch /var/lib/cloud/instance/jenkins-ready
