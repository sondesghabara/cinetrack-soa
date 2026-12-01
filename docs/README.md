# Dossier docs

Après avoir démarré le service SOAP, exportez le WSDL généré :

    curl -o StatistiquesFilms.wsdl "http://localhost:8081/ws/statistiques?wsdl"

Exportez aussi la définition OpenAPI de l'API REST :

    curl -o openapi.json http://localhost:8080/v3/api-docs

Ces deux fichiers sont des livrables du volet SOA.
