Feature: Component and Inventory Management (US-31, US-37, US-38, TS-03, TS-04)

  Background:
    * url 'http://localhost:8091/api/v1'
    * def uniqueId = new java.util.Date().getTime()
    * def newTechnicianUsername = 'tech_us31_' + uniqueId
    * def newTechnicianEmail = 'tech_' + uniqueId + '@karate.com'
    * def componentPath = '/components'
    * def inventoryPath = '/technician-inventories/technician'
    * def componentType = 1
    * def createdComponentName = 'placeholder'

    # 1. SIGN UP NEW TECHNICIAN
    * def signUpRequest =
    """
    {
        "username": "#(newTechnicianUsername)",
        "password": "SecurePassword456",
        "email": "#(newTechnicianEmail)",
        "roles": [ "ROLE_TECHNICIAN" ]
    }
    """
    Given path '/authentication', 'sign-up'
    And request signUpRequest
    When method post
    Then status 201
    * def technicianId = response.id

    # 2. SIGN IN NEW TECHNICIAN
    * def signInRequest = { "username": "#(newTechnicianUsername)", "password": "SecurePassword456" }
    Given path '/authentication', 'sign-in'
    And request signInRequest
    When method post
    Then status 200
    * def authToken = response.token
    * header Authorization = 'Bearer ' + authToken

# ----------------------------------------------------------------------
# TS-03: CREAR COMPONENTE
# ----------------------------------------------------------------------

  Scenario: TS-03 E1 (US-31): Successful Component Creation
    #DADO QUE UN TECNICO AUTENTICADO ENVIA LA INFORMACION COMPLETA DEL COMPONENTE
    * def tempComponentName = 'Resistor Temp ' + new java.util.Date().getTime()
    * def tempNewComponentRequest =
    """
    {
        "name": "#(tempComponentName)",
        "description": "Componente para pruebas",
        "componentTypeId": 1,
        "isActive": true
    }
    """
    Given path componentPath
    And request tempNewComponentRequest

    #CUANDO SE RECIBE EL REQUEST POST PARA CREAR EL COMPONENTE
    When method post

    #ENTONCES EL SISTEMA RESPONDE CON 201 CREATED Y LOS DETALLES DEL NUEVO COMPONENTE
    Then status 201
    * match response contains { id: '#string', name: '#(tempComponentName)', componentTypeId: 1, isActive: true }
    * def newComponentId = parseInt(response.id)
    * def createdComponentName = tempComponentName
    * print 'Component created successfully:', createdComponentName

  Scenario: TS-03 E2.b: Duplicate Component

    #DADO QUE UN TECNICO INTENTA CREAR UN COMPONENTE CON UN NOMBRE QUE YA EXISTE EN SU INVENTARIO
    * def duplicateComponentRequest =
    """
    {
      "name": "#(createdComponentName)",
      "description": "Descripción Duplicada",
      "componentTypeId": #(componentType),
      "isActive": true
    }
    """
    Given path componentPath
    And request duplicateComponentRequest

    #CUANDO ENVIA EL REQUEST POST PARA CREAR EL COMPONENTE
    When method post

    #ENTONCES EL SISTEMA RESPONDE CON 401
    Then status 401
    * print 'Duplicate component creation prevented as expected.'

# ----------------------------------------------------------------------
# TS-04: ACTUALIZAR STOCK DE COMPONENTES
# ----------------------------------------------------------------------
  Scenario: TS-04 E1 (US-37 and US-38): Updates stock successfully
    * def randomEmail = 'tech_' + new java.util.Date().getTime() + '@karate.com'
    * def randomComponentName = 'Resistor Temp ' + new java.util.Date().getTime()

    # --- 1. Create technician profile ---

    Given path 'profiles'
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "firstName": "Auto",
      "lastName": "Technician",
      "email": "#(randomEmail)",
      "street": "Lima",
      "role": "TECHNICIAN",
      "additionalInfoOrCertification": "Certificado Técnico ABC123"
    }
    """
    When method POST
    Then status 201
    * def profileId = response.id

    # --- 2. Create component correctly ---
    Given path 'components'
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "name": "#(randomComponentName)",
      "description": "Componente de prueba para inventario",
      "componentTypeId": 1,
      "isActive": true
    }
    """
    When method POST
    Then status 201
    * def componentId = parseInt(response.id)
    * print 'Componente creado con ID (numérico):', componentId

    # --- 3. Create technician stock (using profileId as technicianId) (US-37) ---
    Given path 'technician-inventories/technician/' + profileId + '/stocks'
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "componentId": #(componentId),
      "quantity": 5,
      "alertThreshold": 2
    }
    """
    When method POST
    Then status 200
    * match response.technicianId == profileId
    * match response.stock[0].componentId == componentId
    * print 'Stock inicial creado correctamente para técnico con ID:', profileId

    # --- 4. Update technician stock ---

    #DADO QUE UN TECNICO QUIERE MODIFICAR LA CANTIDAD DE UN COMPONENTE EN SU INVENTARIO
    Given path 'technician-inventories/technician/' + profileId + '/stocks/' + componentId
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "newQuantity": 50,
      "newAlertThreshold": 1
    }
    """

    #CUANDO ENVIA UN NUEVO VALOR DE STOCK Y UMBRAL DE ALERTA PARA EL COMPONENTE
    When method PUT

    #ENTONCES EL SISTEMA RESPONDE CON 200 Y ACTUALIZA EL STOCK
    Then status 200
    * match response.technicianId == profileId
    * match response.stock[0].componentId == componentId
    * print 'Stock actualizado correctamente para técnico con ID:', profileId


  Scenario: TS-04 E2: Component Inexistent in Inventory (Update)
    * def nonExistentComponentId = 99999
    * def updateStockRequest = { "newQuantity": 10, "newAlertThreshold": 5 }

    #DADO QUE UN TECNICO INTENTA ACTUALIZAR EL STOCK DE UN COMPONENTE CON UN ID QUE NO EXISTE EN SU INVENTARIO
    Given path inventoryPath, technicianId, 'stocks', nonExistentComponentId
    And request updateStockRequest

    #CUANDO ENVIA EL REQUEST PUT
    When method put

    #ENTONCES EL SISTEMA RESPONDE CON 401
    Then status 401
    * print 'Tried updating nonexistent component stock as expected.'


# ----------------------------------------------------------------------
# US-37: Registro de Inventario de Componentes
# ----------------------------------------------------------------------
  Scenario: US-37 - Add a component to technician inventory with stock
    * def componentNameForInventory = 'Condensador Inventario ' + new java.util.Date().getTime()
    * def profileEmail = 'tech_profile_' + new java.util.Date().getTime() + '@karate.com'

    # --- 1. Crear componente ---
    Given path 'components'
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "name": "#(componentNameForInventory)",
      "description": "Componente para inventario técnico",
      "componentTypeId": 1,
      "isActive": true
    }
    """
    When method POST
    Then status 201
    * def componentIdForInventory = parseInt(response.id)
    * print 'Componente creado con ID:', componentIdForInventory

    # --- 2. Crear perfil de técnico (si aún no existe) ---
    Given path 'profiles'
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "firstName": "Auto",
      "lastName": "Technician",
      "email": "#(profileEmail)",
      "street": "Lima",
      "role": "TECHNICIAN",
      "additionalInfoOrCertification": "Certificado Técnico ABC123"
    }
    """
    When method POST
    Then status 201
    * def profileId = response.id
    * print 'Perfil técnico creado con ID:', profileId

    # --- 3. Registrar componente en el inventario del técnico ---

    #DADO QUE UN TÉCNICO DESEA AGREGAR UN NUEVO COMPONENTE A SU INVENTARIO CON UNA CANTIDAD INICIAL
    Given path 'technician-inventories/technician/' + profileId + '/stocks'
    And header Authorization = 'Bearer ' + authToken
    And request
    """
    {
      "componentId": #(componentIdForInventory),
      "quantity": 10,
      "alertThreshold": 2
    }
    """

    #CUANDO REGISTRA EL COMPONENTE CON CANTIDAD INICIAL Y UMBRAL DE ALERTA
    When method POST

    #ENTONCES EL COMPONENTE SE AÑADE A SU INVENTARIO CON EL STOCK CORRESPONDIENTE
    Then status 200
    * match response.technicianId == profileId
    * match response.stock[0].componentId == componentIdForInventory
    * print 'Componente registrado en inventario con stock inicial para técnico ID:', profileId
