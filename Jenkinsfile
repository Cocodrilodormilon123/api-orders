// 🚀 Jenkinsfile - Pipeline de CI/CD para API Orders (Completo y Fiel)
// 📦 Este pipeline automatiza el proceso de construcción, pruebas y despliegue

pipeline {
    agent any

    // 🛠️ Configuración de herramientas necesarias
    tools {
        maven 'MAVEN_HOME'
    }

    // 🔧 Definición de variables globales
    environment {
        DOCKER_IMAGE = 'api-orders:latest'
        APP_CONTAINER_NAME = 'api-orders-app'
        PROJECT_KEY = 'api-orders'
        REPO_URL = 'https://github.com/Cocodrilodormilon123/api-orders.git'
    }

    stages {
        // 📥 Etapa 1: Clonación del repositorio
        stage('Clone') {
            steps {
                timeout(time: 20, unit: 'MINUTES') {
                    echo '🔄 === INICIO: CLONACIÓN DEL REPOSITORIO ==='
                    cleanWs()
                    git branch: 'main', url: "${REPO_URL}"
                    echo '✅ === FIN: CLONACIÓN COMPLETADA ==='
                }
            }
        }

        // 🏗️ Etapa 2: Construcción y Test (Incluye limpieza de puerto 8080)
        stage('Build y Test') {
            steps {
                timeout(time: 20, unit: 'MINUTES') {
                    echo '🧹 Limpiando puerto 8080 y entorno...'
                    // Aseguramos que el puerto esté libre para los tests
                    sh 'fuser -k 8080/tcp || true'
                    sh "docker stop ${APP_CONTAINER_NAME} || true"
                    sh "docker rm ${APP_CONTAINER_NAME} || true"
                    
                    echo '🔨 === INICIO: CONSTRUCCIÓN Y TESTS ==='
                    sh 'mvn clean install'
                    echo '✅ === FIN: CONSTRUCCIÓN COMPLETADA ==='
                }
            }
        }

        // 📊 Etapa 4: Análisis de calidad con SonarQube
        stage('Sonar Analysis') {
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

        // 🎯 Etapa 5: Verificación de calidad
        stage('Quality Gate') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    echo '🎯 === VERIFICACIÓN DE ESTÁNDARES DE CALIDAD ==='
                    waitForQualityGate abortPipeline: true
                    echo '✅ === FIN: VERIFICACIÓN DE CALIDAD COMPLETADA ==='
                }
            }
        }

        // 🚀 Etapa 6: Despliegue de la aplicación
        stage('Deploy Application') {
            steps {
                echo '🚀 === INICIO: PROCESO DE DESPLIEGUE ==='
                script {
                    echo '1️⃣ Construyendo imagen Docker...'
                    sh "docker build -t ${DOCKER_IMAGE} ."
                    
                    echo '2️⃣ Levantando el nuevo contenedor...'
                    sh "docker run -d --name ${APP_CONTAINER_NAME} -p 8080:8080 ${DOCKER_IMAGE}"

                    echo '3️⃣ Esperando inicio de la aplicación...'
                    sleep(15)
                    echo '4️⃣ Mostrando logs de la aplicación:'
                    sh "docker logs --tail 50 ${APP_CONTAINER_NAME}"
                }
                echo '✅ === FIN: DESPLIEGUE COMPLETADO ==='
            }
        }
    }

    // 📝 Acciones post-ejecución
    post {
        always { echo '🏁 === FINALIZACIÓN DEL PIPELINE ===' }
        success { echo '🎉 ✓ Pipeline completado exitosamente' }
        failure { echo '💥 ✗ Pipeline falló' }
    }
}