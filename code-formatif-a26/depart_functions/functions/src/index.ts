import { logger } from "firebase-functions";
import { HttpsError, onCall } from "firebase-functions/v2/https";

export const doubler = onCall((request) => {

    const nombre = request.data.nombre;

    if (!Number.isInteger(nombre)) {
        throw new HttpsError(
            "invalid-argument",
            "Un entier est requis."
        );
    }

    const resultat = nombre * 2;

    logger.info("Nombre reçu :", nombre);
    logger.info("Résultat calculé :", resultat);
    //logger.info("Calcul", {nombre, resultat});

    return {
        resultat: resultat
    };
});