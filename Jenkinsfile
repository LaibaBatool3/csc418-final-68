pipeline {
  agent any
  triggers { pollSCM('H/2 * * * *') }
  options { disableConcurrentBuilds() }
  environment {
    JAVA_HOME = '/opt/jdk17'
    PATH = "/opt/jdk17/bin:/usr/local/bin:${env.PATH}"
    MAVEN_OPTS = '-Xmx256m'
  }
  stages {
    stage('Build') { steps { sh 'mvn -B -ntp clean compile' } }
    stage('Test') {
      steps { sh 'mvn -B -ntp test' }
      post { always { junit 'target/surefire-reports/TEST-*.xml' } }
    }
    stage('Package') {
      steps {
        sh 'mvn -B -ntp -DskipTests package'
        archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
      }
    }
    stage('Image') {
      steps { sh 'docker build -t shopcalc-68:$BUILD_NUMBER .' }
    }
    stage('Approve') {
      steps {
        timeout(time: 5, unit: 'MINUTES') {
          input message: "Deploy build ${env.BUILD_NUMBER} on port 8068?"
        }
      }
    }
    stage('Deploy') { steps { sh 'bash scripts/deploy.sh' } }
    stage('Smoke') { steps { sh 'bash scripts/smoke.sh' } }
  }
  post {
    success { echo 'ShopCalc deployed and both scores verified.' }
    failure { echo 'ShopCalc pipeline failed. Inspect the failed stage and container.' }
    aborted { echo 'Pipeline cancelled or approval timed out.' }
    cleanup {
      sh '''
        set -eu
        docker image ls --format '{{.Repository}}:{{.Tag}}' shopcalc-68 | while read -r tag; do
          case "$tag" in shopcalc-68:[0-9]*)
            if [ -z "$(docker ps -aq --filter ancestor="$tag")" ]; then
              docker image rm "$tag" || echo "Retained $tag"
            fi ;;
          esac
        done
      '''
    }
  }
}
