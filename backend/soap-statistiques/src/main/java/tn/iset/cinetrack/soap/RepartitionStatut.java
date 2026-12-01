package tn.iset.cinetrack.soap;

import jakarta.xml.bind.annotation.XmlAccessType;
import jakarta.xml.bind.annotation.XmlAccessorType;
import jakarta.xml.bind.annotation.XmlType;

/** Nombre de films par statut (type complexe exposé dans le WSDL). */
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "RepartitionStatut", propOrder = {"avoir", "encours", "vu"})
public class RepartitionStatut {

    private int avoir;
    private int encours;
    private int vu;

    public RepartitionStatut() {
    }

    public RepartitionStatut(int avoir, int encours, int vu) {
        this.avoir = avoir;
        this.encours = encours;
        this.vu = vu;
    }

    public int getAvoir() { return avoir; }
    public void setAvoir(int avoir) { this.avoir = avoir; }
    public int getEncours() { return encours; }
    public void setEncours(int encours) { this.encours = encours; }
    public int getVu() { return vu; }
    public void setVu(int vu) { this.vu = vu; }
}
