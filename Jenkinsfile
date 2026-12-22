// CI voor EasyDevOps. Jenkins draait op ITM-BUILD (Windows Server 2022).
// Elke push naar main start deze pipeline via een webhook van GitHub.
pipeline {
    agent any

    triggers { githubPush() }

    options {
        timeout(time: 15, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        DOTNET_CLI_TELEMETRY_OPTOUT = '1'
        DOTNET_NOLOGO = '1'
        APP = 'frontend/EasyDevOps/EasyDevOps.csproj'
        TESTS = 'frontend/EasyDevOps.Tests/EasyDevOps.Tests.csproj'
    }

    stages {
        stage('Restore') {
            steps { bat 'dotnet restore %TESTS%' }
        }
        stage('Build') {
            steps { bat 'dotnet build %TESTS% -c Release --no-restore' }
        }
        stage('Test') {
            steps { bat 'dotnet test %TESTS% -c Release --no-build --logger "junit;LogFilePath=%WORKSPACE%\\testresultaten\\tests.xml"' }
            post { always { junit 'testresultaten/*.xml' } }
        }
        stage('Pakket') {
            // Alleen een geteste versie wordt een pakket. Het buildnummer maakt elk pakket uniek.
            steps {
                bat 'dotnet publish %APP% -c Release -o publish\\%BUILD_NUMBER%'
                powershell 'New-Item -ItemType Directory -Force pakket | Out-Null; Compress-Archive -Force "publish/$env:BUILD_NUMBER/*" "pakket/easydevops-build$env:BUILD_NUMBER.zip"'
                archiveArtifacts artifacts: "pakket/easydevops-build${env.BUILD_NUMBER}.zip", fingerprint: true
            }
        }
    }

    post {
        success { echo 'CI geslaagd: gebouwd, getest en ingepakt.' }
        failure { echo 'CI mislukt: deze versie gaat niet verder.' }
    }
}
