# Tests du service SOAP avec SoapUI

1. Démarrer `films-api` puis `soap-statistiques`.
2. SoapUI : **File > New SOAP Project**
   - Project Name : `StatistiquesFilms`
   - Initial WSDL : `http://localhost:8081/ws/statistiques?wsdl`
   - Cocher « Create sample requests for all operations »
3. Ouvrir la requête de chaque opération (`noteMoyenne`, `repartitionParStatut`, `niveauCinephile`)
   et remplacer `?` par un `idUtilisateur` existant (voir les fichiers .xml de ce dossier).
4. Exécuter (flèche verte) et vérifier la réponse.
5. Ajouter des assertions (clic droit sur la requête > Add Assertion) :
   - SOAP Response
   - Not SOAP Fault
   - Contains : `return`
6. Créer une TestSuite (Generate TestSuite) pour rejouer les 3 opérations en un clic,
   puis enregistrer le projet (`File > Save Project`) sous `StatistiquesFilms-soapui-project.xml`.
7. Test d'erreur : arrêter `films-api` et rappeler une opération : le service renvoie un **SOAP Fault**
   (« API REST injoignable »).
