# Stage 1: Build & Publish
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy csproj and restore dependencies first for better layer caching
COPY learn-ci-cd/learn-ci-cd.csproj learn-ci-cd/
RUN dotnet restore learn-ci-cd/learn-ci-cd.csproj

# Copy the rest of the source and publish
COPY learn-ci-cd/ learn-ci-cd/
RUN dotnet publish learn-ci-cd/learn-ci-cd.csproj -c Release -o /app/publish --no-restore

# Stage 2: Runtime
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080

COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "learn-ci-cd.dll"]
