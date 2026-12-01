import json
import os

import boto3
from boto3.dynamodb.conditions import Key
from botocore.exceptions import ClientError

tabla = boto3.resource("dynamodb").Table(os.environ["TABLA"])


def respuesta(codigo, cuerpo):
    return {
        "statusCode": codigo,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(cuerpo, default=str),
    }


def main(event, context):
    # La identidad viene del token validado por API Gateway, no del cliente
    cliente = event["requestContext"]["authorizer"]["jwt"]["claims"]["sub"]
    metodo = event["requestContext"]["http"]["method"]

    if metodo == "GET":
        r = tabla.query(
            KeyConditionExpression=Key("PK").eq(f"CLIENTE#{cliente}"),
            ScanIndexForward=False,
        )
        return respuesta(200, r["Items"])

    pedido = json.loads(event.get("body") or "{}")
    if int(pedido.get("total", 0)) <= 0:
        return respuesta(400, {"error": "el total debe ser mayor que cero"})
    item = {
        "PK": f"CLIENTE#{cliente}",
        "SK": f"PEDIDO#{pedido['fecha']}#{pedido['pedido_id']}",
        "estado": "RECIBIDO",
        "fecha": pedido["fecha"],
        "total": int(pedido["total"]),
    }
    try:
        tabla.put_item(Item=item, ConditionExpression="attribute_not_exists(PK)")
    except ClientError:
        return respuesta(409, {"error": "el pedido ya existe"})
    return respuesta(201, item)
