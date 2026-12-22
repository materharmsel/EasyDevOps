// Pipeline van EasyDevOps. Jenkins draait op ITM-BUILD (Windows Server 2022).
// Elke push naar main start deze pipeline via een webhook van GitHub.
//   CI:                     Restore, Build, Test, Security code, Image, Security image
//   Continuous Delivery:    Klaarzetten, API-test met Newman, daarna wachten op Akkoord
//   Continuous Deployment:  hetzelfde, maar zonder Akkoord

// Stuurt een opdracht naar ITM-APP. De sleutel mag daar alleen uitrol.sh starten.
def itmApp(String opdracht, String invoer = '') {
    withCredentials([sshUserPrivateKey(credentialsId: 'itm-app-uitrol', keyFileVariable: 'SLEUTEL', usernameVariable: 'WIE')]) {
        bat "@${invoer}ssh -i \"%SLEUTEL%\" -o UserKnownHostsFile=C:/ci/ssh/known_hosts -o BatchMode=yes %WIE%@192.168.139.140 ${opdracht}"
    }
}

pipeline {
    agent any

    triggers { githubPush() }

    parameters {
        choice(name: 'UITROL', choices: ['volgens Jenkinsfile', 'akkoord', 'automatisch'],
               description: 'akkoord = Continuous Delivery, automatisch = Continuous Deployment')
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '30'))
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        DOTNET_CLI_TELEMETRY_OPTOUT = '1'
        DOTNET_NOLOGO = '1'
        TESTS = 'frontend/EasyDevOps.Tests/EasyDevOps.Tests.csproj'
        VERSIE = "0.3.${env.BUILD_NUMBER}"
        // Hier kiest ITM: 'akkoord' of 'automatisch'.
        STANDAARD = 'automatisch'
        WIJZE = "${params.UITROL in ['akkoord', 'automatisch'] ? params.UITROL : STANDAARD}"
    }

    stages {
        stage('Restore') {
            steps {
                bat 'git clean -fdxq -e tests/api/node_modules'   // geen resten van een vorige build, behalve Newman
                bat 'dotnet restore %TESTS%'
            }
        }
        stage('Build') {
            steps { bat 'dotnet build %TESTS% -c Release --no-restore -p:Version=%VERSIE%' }
        }
        stage('Test') {
            options { timeout(time: 10, unit: 'MINUTES') }
            steps { bat 'dotnet test %TESTS% -c Release --no-build --logger "junit;LogFilePath=%WORKSPACE%\\testresultaten\\tests.xml"' }
            post { always { junit 'testresultaten/*.xml' } }
        }
        stage('Security code') {
            // Trivy zoekt lekken in de NuGet-pakketten, geheimen in de code en fouten in de Dockerfile.
            // HIGH of CRITICAL: de pipeline stopt.
            options { timeout(time: 10, unit: 'MINUTES') }
            steps {
                bat 'C:\\ci\\trivy\\trivy.exe fs --cache-dir C:\\ci\\trivy\\cache --scanners vuln,secret,misconfig --severity HIGH,CRITICAL --exit-code 1 --no-progress --skip-dirs tests/api/node_modules --output trivy-code.txt .'
            }
            post { always { bat '@type trivy-code.txt'; archiveArtifacts artifacts: 'trivy-code.txt', allowEmptyArchive: true } }
        }
        stage('Image') {
            options { timeout(time: 15, unit: 'MINUTES') }
            steps { script { itmApp("bouw ${env.VERSIE} ${env.GIT_COMMIT}", 'git -c core.autocrlf=false archive --format=tar HEAD:frontend | ') } }
        }
        stage('Security image') {
            options { timeout(time: 10, unit: 'MINUTES') }
            steps { script { itmApp("scan ${env.VERSIE}") } }
        }
        stage('Klaarzetten') {
            // De nieuwe versie draait naast de oude, op de kleur die niet live is.
            steps { script { itmApp("klaarzetten ${env.VERSIE}") } }
        }
        stage('API-test') {
            // Newman voert de Postman-collectie uit op de versie die klaarstaat (poort 5120-5122).
            // Een test die faalt, stopt de pipeline. De live versie verandert dan niet.
            options { timeout(time: 5, unit: 'MINUTES') }
            steps {
                dir('tests/api') {
                    withEnv(['PATH+NODE=C:\\ci\\node']) {
                        // Newman alleen opnieuw installeren als package-lock.json is veranderd.
                        bat '@fc /b package-lock.json node_modules\\.gezet >nul 2>&1 || (call npm ci --ignore-scripts --no-audit --no-fund --loglevel=error && copy /y package-lock.json node_modules\\.gezet >nul)'
                        bat '@chcp 65001 >nul & npx --no-install newman run easydevops.postman_collection.json --iteration-data vestigingen.json --env-var versie=%VERSIE% --color off --reporters cli,junit --reporter-junit-export "%WORKSPACE%\\testresultaten\\api.xml"'
                    }
                }
            }
            post { always { junit 'testresultaten/api.xml' } }
        }
        stage('Akkoord') {
            when { beforeInput true; environment name: 'WIJZE', value: 'akkoord' }
            options { timeout(time: 8, unit: 'HOURS') }
            input {
                message 'Deze versie live zetten voor Utrecht, Dusseldorf en Orange? Testen kan op poort 5120, 5121 en 5122.'
                ok 'Zet live'
                submitter 'itm-beheer'
                submitterParameter 'DOOR'
            }
            steps { echo "Akkoord gegeven door ${DOOR}" }
        }
        stage('Live') {
            steps { script { itmApp("live ${env.VERSIE}") } }
        }
    }

    post {
        success { echo "Versie ${env.VERSIE} staat live (${env.WIJZE})." }
        failure { echo "Versie ${env.VERSIE} gaat niet verder. De versie die live was, blijft live." }
    }
}
