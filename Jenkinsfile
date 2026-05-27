pipeline {
    agent any

    // Agregamos esto por si tu Jenkins necesita saber dónde está Maven
    tools {
        maven 'MAVEN_HOME'
    }

    environment {
        PROJECT_KEY = 'api-orders'
        DOCKER_IMAGE = 'api-orders:latest'
        CONTAINER_NAME = 'api-orders-app'
    }

    stages {
        stage('📥 Checkout') {
            steps {
                checkout scm
            }
        }

        stage('🏗️ Build y Test') {
            steps {
                sh 'mvn clean install'
            }
        }

        stage('📊 Análisis SonarQube') {
            steps {
                withSonarQubeEnv('sonarqube') { 
                    // ¡AQUÍ ESTABA EL DETALLE! Cambiado a comillas dobles
                    sh "mvn sonar:sonar -Dsonar.projectKey=${PROJECT_KEY}"
                }
            }
        }

        stage('🐳 Docker Build & Deploy') {
            steps {
                script {
                    sh "docker build -t ${DOCKER_IMAGE} ."
                    
                    // Detener y eliminar el contenedor anterior si existe
                    sh "docker stop ${CONTAINER_NAME} || true"
                    sh "docker rm ${CONTAINER_NAME} || true"
                    
                    // Levantar el nuevo contenedor
                    sh "docker run -d --name ${CONTAINER_NAME} -p 8080:8080 ${DOCKER_IMAGE}"
                }
            }
        }
    }
}