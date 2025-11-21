import functions_framework
from flask import jsonify
from google.cloud import storage
import os


def upload_to_gcs(bucket_name, filename, content=""):
    """
    Sube un archivo al bucket de GCS.

    Args:
        bucket_name (str): Nombre del bucket
        filename (str): Nombre del archivo a crear
        content (str): Contenido del archivo (vacío por defecto)

    Returns:
        str: URL pública del archivo subido
    """
    try:
        # Inicializar cliente de GCS
        storage_client = storage.Client()
        bucket = storage_client.bucket(bucket_name)
        blob = bucket.blob(filename)

        # Subir el contenido (archivo en blanco si content está vacío)
        blob.upload_from_string(content)

        return f"gs://{bucket_name}/{filename}"
    except Exception as e:
        raise Exception(f"Error subiendo archivo a GCS: {str(e)}")


@functions_framework.http
def normalize_filename(request):
    """
    Cloud Function que normaliza nombres de archivo y los sube a GCS.

    Recibe:
        - filename (str): Nombre del archivo a normalizar

    Retorna:
        - JSON con el nombre original, normalizado y confirmación de subida a GCS

    Ejemplo:
        POST con body: {"filename": "Mi Archivo De Prueba.txt"}
        Retorna: {"original": "Mi Archivo De Prueba.txt",
                  "normalized": "mi_archivo_de_prueba.txt",
                  "update_to_gcs": true,
                  "gcs_path": "gs://bucket/mi_archivo_de_prueba.txt"}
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
        bucket_name = os.environ.get("GCS_BUCKET_NAME")

        # Validar que tenemos un bucket name
        if not bucket_name:
            return jsonify({
                "error": "Variable de entorno GCS_BUCKET_NAME no configurada"
            }), 500, headers

        # NORMALIZACIÓN:
        normalized_filename = original_filename.lower().replace(" ", "_").replace("-", "_")

        # Subir archivo en blanco a GCS
        gcs_path = upload_to_gcs(bucket_name, normalized_filename, content="")

        # Respuesta exitosa
        return jsonify({
            "success": True,
            "original": original_filename,
            "normalized": normalized_filename,
            "update_to_gcs": True,
            "gcs_path": gcs_path
        }), 200, headers

    except Exception as e:
        # Manejo de errores
        return jsonify({
            "success": False,
            "error": str(e),
            "update_to_gcs": False
        }), 500, headers
