// 🚀 Jenkinsfile - Pipeline de CI/CD para API Orders (Completo)
pipeline {
    agent any

    tools {
        maven 'MAVEN_HOME'
    }

    environment {
        DOCKER_IMAGE = 'api-orders:latest'
        APP_CONTAINER_NAME = 'api-orders-app'
        PROJECT_KEY = 'api-orders'
        REPO_URL = 'https://github.com/Cocodrilodormilon123/api-orders.git'
    }

    stages {
        stage('📥 Clone') {
            steps {
                timeout(time: 20, unit: 'MINUTES') {
                    echo '🔄 === INICIO: CLONACIÓN DEL REPOSITORIO ==='
                    cleanWs()
                    git branch: 'main', url: "${REPO_URL}"
                    echo '✅ === FIN: CLONACIÓN COMPLETADA ==='
                }
            }
        }

        stage('🏗️ Build y Test') {
            steps {
                timeout(time: 20, unit: 'MINUTES') {
                    echo '🧹 Limpiando puerto 8080 y entorno...'
                    // Forzamos liberación del puerto 8080 y eliminación de contenedores previos
                    sh 'fuser -k 8080/tcp || true'
                    sh "docker stop ${APP_CONTAINER_NAME} || true"
                    sh "docker rm ${APP_CONTAINER_NAME} || true"
                    
                    echo '🔨 === INICIO: CONSTRUCCIÓN Y TESTS ==='
                    sh 'mvn clean install'
                    echo '✅ === FIN: CONSTRUCCIÓN COMPLETADA ==='
                }
            }
        }

        stage('📊 Análisis SonarQube') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    echo '📊 === INICIO: ANÁLISIS DE CALIDAD ==='
                    withSonarQubeEnv('sonarqube') {
                        sh "mvn org.sonarsource.scanner.maven:sonar-maven-plugin:3.9.0.2155:sonar -Dsonar.projectKey=${PROJECT_KEY} -Pcoverage"
                    }
                    echo '✅ === FIN: ANÁLISIS DE CALIDAD COMPLETADO ==='
                }
            }
        }

        stage('🎯 Quality Gate') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    echo '🎯 === VERIFICACIÓN DE ESTÁNDARES ==='
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('🚀 Deploy Application') {
            steps {
                echo '🚀 === INICIO: PROCESO DE DESPLIEGUE ==='
                script {
                    echo '1️⃣ Construyendo imagen Docker...'
                    sh "docker build -t ${DOCKER_IMAGE} ."
                    
                    echo '2️⃣ Levantando nuevo contenedor...'
                    sh "docker run -d --name ${APP_CONTAINER_NAME} -p 8080:8080 ${DOCKER_IMAGE}"

                    sleep(15)
                    echo '3️⃣ Logs de la aplicación:'
                    sh "docker logs --tail 50 ${APP_CONTAINER_NAME}"
                }
            }
        }
    }

    post {
        always { echo '🏁 === FINALIZACIÓN DEL PIPELINE ===' }
        success { echo '🎉 ✓ Pipeline completado exitosamente' }
        failure { echo '💥 ✗ Pipeline falló' }
    }
}