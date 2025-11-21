import functions_framework
import json
from flask import jsonify


@functions_framework.http
def normalize_filename(request):
    """
    Cloud Function que normaliza nombres de archivo.

    Recibe:
        - filename (str): Nombre del archivo a normalizar

    Retorna:
        - JSON con el nombre original y normalizado

    Ejemplo:
        POST con body: {"filename": "Mi Archivo De Prueba.txt"}
        Retorna: {"original": "Mi Archivo De Prueba.txt",
                  "normalized": "mi_archivo_de_prueba.txt"}
    """

    # Manejar CORS para requests desde navegador
    if request.method == "OPTIONS":
        headers = {
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Methods": "POST",
            "Access-Control-Allow-Headers": "Content-Type",
        }
        return ("", 204, headers)

    # Headers para la respuesta
    headers = {
        "Access-Control-Allow-Origin": "*"
    }

    try:
        # Obtener datos del request
        request_json = request.get_json(silent=True)

        # Validar que se envió filename
        if not request_json or "filename" not in request_json:
            return jsonify({
                "error": "Falta el parámetro 'filename' en el body",
                "ejemplo": {
                    "filename": "Mi Archivo.txt"
                }
            }), 400, headers

        original_filename = request_json["filename"]

        # NORMALIZACIÓN:
        normalized_filename = original_filename.lower().replace(" ", "_")

        # Respuesta exitosa
        return jsonify({
            "success": True,
            "original": original_filename,
            "normalized": normalized_filename,
            "transformations_applied": [
                "lowercase",
                "spaces_to_underscores"
            ]
        }), 200, headers

    except Exception as e:
        # Manejo de errores
        return jsonify({
            "success": False,
            "error": str(e)
        }), 500, headers
