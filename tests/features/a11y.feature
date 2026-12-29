Feature: accesibilidad de la pagina home    
    Scenario: la home cumple con el nivel A
        Given Cesar abre Juice Shop
        When se audita la accesibilidad de la pagina home
        Then el reporte queda guardado
        And no hay violaciones de nivel A