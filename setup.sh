#!/bin/bash
echo "=== Installing Jenkins ==="
docker run -d \
	--name jenkins \
	-p 8080:8080 -p 50000:50000 \
	-v jenkins_home:/var/jenkins_home \
	-v /var/run/docker.sock:/var/run/docker.sock \
	jenkins/jenkins:lts
echo "=== Waiting for Jenkins to start ==="
sleep 40
echo "=== Jenkins Admin Password ==="
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
echo "=== Copying kubeconfig to Jenkins ==="
docker exec -u root jenkins mkdir -p /var/jenkins_home/.kube
docker cp ~/.kube/config jenkins:/var/jenkins_home/.kube/config
docker exec -u root jenkins chmod 644 /var/jenkins_home/.kube/config
docker exec -u root jenkins chmod 666 /var/run/docker.sock
echo "=== Done! Jenkins running at http://$(curl -s ifconfig.me):8080 ==="
