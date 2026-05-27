// 🚀 Jenkinsfile - Pipeline de CI/CD para API Orders (Fiel a la estructura original)
// 📦 Este pipeline automatiza el proceso de construcción, pruebas y despliegue

pipeline {
    agent any

    // 🛠️ Configuración de herramientas necesarias
    tools {
        maven 'MAVEN_HOME'
    }

    // 🔧 Definición de variables globales adaptadas a api-orders
    environment {
        DOCKER_PROJECT_NAME = 'api-orders-project'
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

        // 🏗️ Etapa 2: Construcción del proyecto
        stage('Build') {
            steps {
                timeout(time: 20, unit: 'MINUTES') {
                    echo '🔨 === INICIO: CONSTRUCCIÓN DEL PROYECTO ==='
                    sh 'mvn -DskipTests clean package'
                    echo '✅ === FIN: CONSTRUCCIÓN COMPLETADA ==='
                }
            }
        }

        // 🧪 Etapa 3: Ejecución de pruebas
        stage('Test') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    echo '🧪 === INICIO: EJECUCIÓN DE PRUEBAS ==='
                    sh 'mvn test'
                    echo '✅ === FIN: PRUEBAS COMPLETADAS ==='
                }
            }
        }

        // 📊 Etapa 4: Análisis de calidad con SonarQube
        stage('Sonar Analysis') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    echo '📊 === INICIO: ANÁLISIS DE CALIDAD ==='
                    withSonarQubeEnv('sonarqube') {
                        // Usamos comillas dobles para que reconozca la variable PROJECT_KEY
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
                    // 🧹 Limpieza de despliegue anterior
                    echo '1️⃣ Limpiando despliegue anterior...'
                    try {
                        sh "docker stop ${APP_CONTAINER_NAME} || true"
                        sh "docker rm ${APP_CONTAINER_NAME} || true"
                    } catch (Exception e) {
                        echo "⚠️ Advertencia: ${e.getMessage()}"
                    }

                    // 🏗️ Construcción y levantamiento de servicios
                    echo '2️⃣ Construyendo imagen y levantando contenedor...'
                    sh "docker build -t api-orders:latest ."
                    sh "docker run -d --name ${APP_CONTAINER_NAME} -p 8080:8080 api-orders:latest"

                    // ⏳ Espera y verificación
                    sleep(15)
                    echo '3️⃣ Mostrando logs de la aplicación:'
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