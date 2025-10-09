Feature: Ratings CRUD operations

  Background: Authentication and capture of the user
    * url 'http://localhost:8091'
    * def auth = callonce read('../authentication-setup.feature')

    * def authToken = auth.response.authToken
    * def currentTechnicianId = auth.response.currentTechnicianId

  # ----------------------------------------------------------------------
  # PRUEBAS DE ÉXITO (Requieren Token Válido)
  # ----------------------------------------------------------------------

  Scenario: Ratings Full LyfeCycle (Create, Get, Update Status)
    # --------------------------------------------------
    # 1. POST Ratings (Create)
    # --------------------------------------------------
    * def expectedRequestId = 1004
    * def createRatingRequest =
      """
      {
        "requestId": '#(expectedRequestId)',
        "score": 1,
        "comment": "Buen servicio",
        "raterId": "1",
        "technicianId": '#(currentTechnicianId)'
      }
      """
    Given path '/api/v1/ratings'
    And header Authorization = 'Bearer ' + authToken
    And request createRatingRequest
    When method post
    Then status 201
    And match response == "#string"