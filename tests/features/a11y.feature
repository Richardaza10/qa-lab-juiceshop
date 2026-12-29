Feature: accesibilidad de la pagina home    
    scenario: la home cumple con el nivel A
        Given Cesar abre Juice Shop
        when se audita la accesibilidad de la pagina home
        Then el reporte queda guardado
        and no hay violaciones de nivel A