package tn.iset.cinetrack.soap;

import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;
import java.util.List;

/**
 * Service SOAP StatistiquesFilms (approche Bottom-Up : le WSDL est généré à partir de cette classe).
 * Opérations : noteMoyenne, repartitionParStatut, niveauCinephile.
 */
@WebService(serviceName = "StatistiquesFilms",
        portName = "StatistiquesFilmsPort",
        targetNamespace = "http://soa.cinetrack.iset.tn/")
public class StatistiquesFilms {

    private final FilmsApiClient api = new FilmsApiClient();

    /** Moyenne des notes personnelles (de 1 à 5) ; 0 si aucun film noté. */
    @WebMethod(operationName = "noteMoyenne")
    public double noteMoyenne(@WebParam(name = "idUtilisateur") long idUtilisateur) {
        List<FilmResume> films = api.films(idUtilisateur);
        double somme = 0;
        int nombre = 0;
        for (FilmResume f : films) {
            if (f.note() > 0) {
                somme += f.note();
                nombre++;
            }
        }
        return nombre == 0 ? 0.0 : Math.round(somme / nombre * 100.0) / 100.0;
    }

    /** Nombre de films à voir, en cours et vus. */
    @WebMethod(operationName = "repartitionParStatut")
    public RepartitionStatut repartitionParStatut(@WebParam(name = "idUtilisateur") long idUtilisateur) {
        int avoir = 0;
        int encours = 0;
        int vu = 0;
        for (FilmResume f : api.films(idUtilisateur)) {
            switch (f.statut()) {
                case "avoir" -> avoir++;
                case "encours" -> encours++;
                case "vu" -> vu++;
                default -> { }
            }
        }
        return new RepartitionStatut(avoir, encours, vu);
    }

    /** Message de niveau selon le nombre de films vus. */
    @WebMethod(operationName = "niveauCinephile")
    public String niveauCinephile(@WebParam(name = "idUtilisateur") long idUtilisateur) {
        int vus = repartitionParStatut(idUtilisateur).getVu();
        String niveau;
        if (vus == 0) {
            niveau = "Nouveau spectateur";
        } else if (vus < 5) {
            niveau = "Spectateur débutant";
        } else if (vus < 15) {
            niveau = "Cinéphile amateur";
        } else {
            niveau = "Cinéphile confirmé";
        }
        return niveau + " (" + vus + " vu" + (vus > 1 ? "s" : "") + ")";
    }
}
