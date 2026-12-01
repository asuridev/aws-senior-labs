import json


def main(event, context):
    fallidos = []
    for mensaje in event["Records"]:
        try:
            pedido = json.loads(mensaje["body"])
            if int(pedido.get("total", 0)) <= 0:
                raise ValueError("total invalido")
            print(json.dumps({"mensaje": "cobro procesado", "pedido_id": pedido["pedido_id"]}))
        except Exception as error:
            print(json.dumps({"error": str(error), "messageId": mensaje["messageId"]}))
            fallidos.append({"itemIdentifier": mensaje["messageId"]})
    # Solo los mensajes listados vuelven a la cola; el resto se borra
    return {"batchItemFailures": fallidos}
