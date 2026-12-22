# EasyDevOps - Dockerfile voor de frontend (.NET 10)
# Bouwen vanuit de map frontend:  docker build -t easydevops:<versie> .

# Fase 1: bouwen. Dit image heeft de SDK: compiler, NuGet, dotnet publish.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
# Eerst alleen het projectbestand. Zo blijft de laag met pakketten in de cache
# zolang het projectbestand niet verandert.
COPY EasyDevOps/EasyDevOps.csproj EasyDevOps/
RUN dotnet restore EasyDevOps/EasyDevOps.csproj
COPY EasyDevOps/ EasyDevOps/
# De pipeline geeft het versienummer mee, bijvoorbeeld 0.3.12.
ARG VERSIE=0.3.0
RUN dotnet publish EasyDevOps/EasyDevOps.csproj -c Release --no-restore -p:Version=$VERSIE -o /app

# Fase 2: draaien. Dit image heeft alleen de ASP.NET runtime, geen SDK en geen broncode.
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app .
# Standaardpoort van de officiele .NET-images.
EXPOSE 8080
# Niet als root draaien. APP_UID zit in het image van Microsoft.
USER $APP_UID
ENTRYPOINT ["dotnet", "EasyDevOps.dll"]
