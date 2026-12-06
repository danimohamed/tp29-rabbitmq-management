# TP 29 — RabbitMQ (Management) avec Docker : Exchange, Queue, Binding, Publish & Consume

Mise en place d'un broker **RabbitMQ** via Docker (image `management`), puis réalisation du cycle
complet **envoi → routage → stockage → lecture** avec l'interface web de gestion :
exchange `2iteExchange` (direct, durable), queue `2iteQueue` (durable), binding et lecture des messages.

## Interface de gestion (Overview)

![RabbitMQ Overview](screenshots/01-overview.png)

## Exchange `2iteExchange` (direct, durable)

![Exchange 2iteExchange](screenshots/03-exchange-2iteExchange.png)

## Queue `2iteQueue` et lecture des messages

Les messages publiés dans l'exchange sont routés vers la queue (binding). La section
*Get messages* avec **Nack message requeue true** permet de relire un message sans le supprimer.

![Queue 2iteQueue](screenshots/05-get-message.png)

## Architecture

```mermaid
flowchart LR
    P["Producteur<br/>Publish message"] -->|routing key vide| X["Exchange 2iteExchange<br/>type: direct · durable"]
    X -->|binding| Q["Queue 2iteQueue<br/>classic · durable"]
    Q --> C["Consommateur<br/>Get messages (Nack + requeue)"]
```

## Étapes réalisées

| Étape | Action | Résultat |
|---|---|---|
| 1 | `docker pull rabbitmq:3.12.9-management` | Image management disponible |
| 2 | `docker run -d --hostname rabbit --name rabbit-server -p 15672:15672 -p 5672:5672 ...` | Conteneur `rabbit-server` démarré |
| 3 | `http://localhost:15672` — `guest` / `guest` | Accès à l'interface (Overview, Exchanges, Queues) |
| 4 | Ajout de l'exchange `2iteExchange` (direct, durable) | Exchange visible dans la liste |
| 5 | Ajout de la queue `2iteQueue` (classic, durable) | Queue visible dans *Queues and Streams* |
| 6 | Binding `2iteExchange` → `2iteQueue` (routing key vide) | Message publié avec `routed = true` |
| 7 | *Publish message* : `Hi I'm Oussama from RabbitMQ WebUI` | Compteur *Ready* > 0 |
| 8 | *Get messages* (Nack + requeue true) | Payload affiché, message conservé |

## Exécution

```bash
# Broker RabbitMQ avec interface de gestion
docker pull rabbitmq:3.12.9-management
docker run -d --hostname rabbit --name rabbit-server \
  -p 15672:15672 -p 5672:5672 rabbitmq:3.12.9-management

# Vérification
docker ps --filter name=rabbit-server
# Interface : http://localhost:15672 (guest / guest)

# Topologie + message, via l'API Management (script tp29-setup.ps1)
powershell -ExecutionPolicy Bypass -File tp29-setup.ps1
```

Le script `tp29-setup.ps1` reproduit les étapes de l'interface : création de l'exchange direct
durable, de la queue durable, du binding et publication d'un message (routing key vide).

```powershell
# Lecture non destructive d'un message (Nack + requeue)
curl.exe -u guest:guest -H "content-type: application/json" `
  -X POST http://localhost:15672/api/queues/%2F/2iteQueue/get `
  -d '{"count":1,"ackmode":"nack_requeue_true","encoding":"auto"}'
```

## Nettoyage

```bash
docker stop rabbit-server && docker rm rabbit-server
```

Stack : RabbitMQ 3.12.9 (tag `management`) · Docker Engine 29 · API HTTP RabbitMQ Management.
