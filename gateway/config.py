import os
class GatewayConfig:
 VECTOR_CORE_URL=os.getenv('VECTOR_CORE_URL','http://127.0.0.1:7860/api/recommendations')
 GATEWAY_DB=os.getenv('GATEWAY_DB','gateway_management.db')
 HOST=os.getenv('GATEWAY_HOST','127.0.0.1')
 PORT=int(os.getenv('GATEWAY_PORT','5000'))
 AUTH_CHALLENGE='Authorize Session Context for Cinema Mesh System ID: '
