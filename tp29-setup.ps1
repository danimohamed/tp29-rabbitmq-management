param(
    [string]$Rabbit = 'http://localhost:15672',
    [string]$Exchange = '2iteExchange',
    [string]$Queue = '2iteQueue',
    [string]$RoutingKey = ''
)
# Cree l'exchange 2iteExchange, la queue 2iteQueue, le binding et publie un message
# via l'API HTTP de RabbitMQ Management (equivalent aux etapes de l'interface web).
$pair = "guest:guest"
$b64 = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair))
$headers = @{ Authorization = "Basic $b64" }
$bodyType = "application/json"

Invoke-RestMethod -Uri "$Rabbit/api/exchanges/%2F/$Exchange" -Method Put -Headers $headers -ContentType $bodyType `
    -Body '{"type":"direct","durable":true,"auto_delete":false,"internal":false,"arguments":{}}'
Write-Output "exchange $Exchange cree (direct, durable)"

$encodedQueue = [uri]::EscapeDataString($Queue)
Invoke-RestMethod -Uri "$Rabbit/api/queues/%2F/$encodedQueue" -Method Put -Headers $headers -ContentType $bodyType `
    -Body '{"durable":true,"auto_delete":false,"arguments":{}}'
Write-Output "queue $Queue creee (durable)"

Invoke-RestMethod -Uri "$Rabbit/api/bindings/%2F/e/$Exchange/q/$encodedQueue" -Method Post -Headers $headers -ContentType $bodyType `
    -Body ('{"routing_key":"' + $RoutingKey + '","arguments":{}}')
Write-Output "binding $Exchange -> $Queue (routing key '$RoutingKey')"

$payload = '{"properties":{},"routing_key":"' + $RoutingKey + '","payload":"Hi I''m Oussama from RabbitMQ WebUI","payload_encoding":"string"}'
$result = Invoke-RestMethod -Uri "$Rabbit/api/exchanges/%2F/$Exchange/publish" -Method Post -Headers $headers -ContentType $bodyType -Body $payload
Write-Output "publish routed=$($result.routed)"

Start-Sleep -Seconds 1
$queueInfo = Invoke-RestMethod -Uri "$Rabbit/api/queues/%2F/$encodedQueue" -Headers $headers
Write-Output ("messages_ready={0} messages={1} consumers={2}" -f $queueInfo.messages_ready, $queueInfo.messages, $queueInfo.consumers)
