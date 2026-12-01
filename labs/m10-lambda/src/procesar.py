import json
import os
import urllib.parse

import boto3

s3 = boto3.client("s3")
tabla = boto3.resource("dynamodb").Table(os.environ["TABLA"])


def main(event, context):
    for registro in event["Records"]:
        bucket = registro["s3"]["bucket"]["name"]
        clave = urllib.parse.unquote_plus(registro["s3"]["object"]["key"])
        pedido = json.loads(s3.get_object(Bucket=bucket, Key=clave)["Body"].read())
        tabla.put_item(Item={
            "PK": f"CLIENTE#{pedido['cliente_id']}",
            "SK": f"PEDIDO#{pedido['fecha']}#{pedido['pedido_id']}",
            "estado": "RECIBIDO",
            "fecha": pedido["fecha"],
            "total": int(pedido["total"]),
            "origen": clave,
        })
        print(json.dumps({"mensaje": "pedido guardado", "pedido_id": pedido["pedido_id"]}))
