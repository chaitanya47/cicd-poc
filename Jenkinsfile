pipeline {
	agent any
	environment {
		IMAGE = "DOCKERHUB_USER/cicd-poc"
		TAG = "${env.BUILD_NUMBER}"
	}
	stages {
		stage('Checkout') {
			steps { checkout scm }
		}
		stage('Build Docker Image') {
			steps {
				sh "docker build -t ${IMAGE}:${TAG} ."
				sh "docker tag ${IMAGE}:${TAG} ${IMAGE}:latest"
			}
		}
		stage('Push to Registry') {
			steps {
				withCredentials([usernamePassword(
					credentialsId: 'dockerhub-creds',
					usernameVariable: 'USER',
					passwordVariable: 'PASS')]) {
					sh "echo $PASS | docker login -u $USER --password-stdin"
					sh "docker push ${IMAGE}:${TAG}"
					sh "docker push ${IMAGE}:latest"
				}
			}
		}
		stage('Deploy to Kubernetes') {
			steps {
				sh "sed -i 's|DOCKERHUB_USER/cicd-poc:latest|${IMAGE}:${TAG}|g' k8s-deployment.yaml"
				sh "kubectl apply -f k8s-deployment.yaml"
				sh "kubectl rollout status deployment/cicd-app"
			}
		}
		stage('Verify') {
			steps {
				sh "kubectl get pods -l app=cicd-app"
				sh "kubectl get svc cicd-app-svc"
			}
		}
	}
	post {
		failure {
			sh "kubectl rollout undo deployment/cicd-app"
		}
	}
}
