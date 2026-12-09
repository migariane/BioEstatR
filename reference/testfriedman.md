# Test no parametrico de Friedman para mas de dos muestras relacionadas (medidas repetidas)

Contraste no parametrico para comparar tres o mas condiciones u
ocasiones de medida sobre los mismos sujetos (medidas repetidas /
bloques completos aleatorizados). Informa el estadistico de Friedman, el
W de Kendall como tamano del efecto y, si se solicita, las comparaciones
por pares (Wilcoxon apareado con correccion de Bonferroni). (Omision
deliberada de tildes por compatibilidad)

## Usage

``` r
testfriedman(..., postxh = FALSE, grf = TRUE, alfa = 0.05, decs = 3)
```

## Arguments

- ...:

  vectores numericos de igual longitud, uno por condicion/ocasion de
  medida (al menos tres). El nombre del argumento, o la expresion
  pasada, se usa como etiqueta de la condicion.

- postxh:

  valor logico: si postxh=TRUE anade las comparaciones por pares. Por
  defecto = FALSE.

- grf:

  valor logico: si grf=TRUE anade un diagrama de cajas por condicion.
  Por defecto = TRUE.

- alfa:

  valor real \< 1: error alfa. Por defecto = 0.05.

- decs:

  valor entero: precision decimal para la salida de resultados. Por
  defecto = 3.

## Value

Informe con estadisticos de orden por condicion, el resultado del test
de Friedman, el W de Kendall y, opcionalmente, las comparaciones por
pares.

## References

Friedman, M. (1937). The use of ranks to avoid the assumption of
normality implicit in the analysis of variance. Journal of the American
Statistical Association, 32(200), 675-701.

Kendall, M. G., & Babington Smith, B. (1939). The problem of m rankings.
Annals of Mathematical Statistics, 10(3), 275-287.

## Examples

``` r
t0 <- c(10, 12, 9, 11, 13, 8, 14, 10, 9, 12)
t1 <- c(12, 13, 10, 12, 14, 9, 16, 11, 10, 14)
t2 <- c(15, 16, 12, 15, 17, 11, 18, 13, 12, 16)
testfriedman(t0, t1, t2)
#> 
#> Test de Friedman para 3 muestras relacionadas (medidas repetidas) 
#> --------------------------------------------------------------------
#> # Informacion muestral ---
#> 
#>  Condicion  n Mediana     Q1     Q3
#>         t0 10  10.500  9.250 12.000
#>         t1 10  12.000 10.250 13.750
#>         t2 10  15.000 12.250 16.000
#> 
#> # Test ---
#> 
#>   chi2 = 20.000; df = 2; p < 0.001
#> 
#> # Tamano del efecto ---
#> 
#>   W de Kendall = 1.000  (criterio: 0.1 pequeno; 0.3 mediano; >0.5 grande)

testfriedman(t0, t1, t2, postxh = TRUE, grf = FALSE)
#> 
#> Test de Friedman para 3 muestras relacionadas (medidas repetidas) 
#> --------------------------------------------------------------------
#> # Informacion muestral ---
#> 
#>  Condicion  n Mediana     Q1     Q3
#>         t0 10  10.500  9.250 12.000
#>         t1 10  12.000 10.250 13.750
#>         t2 10  15.000 12.250 16.000
#> 
#> # Test ---
#> 
#>   chi2 = 20.000; df = 2; p < 0.001
#> 
#> # Tamano del efecto ---
#> 
#>   W de Kendall = 1.000  (criterio: 0.1 pequeno; 0.3 mediano; >0.5 grande)
#> 
#> # Comparaciones por pares (Wilcoxon apareado, Bonferroni) ---
#> 
#>  Comparacion p_ajustado
#>     t0 vs t1      0.006
#>     t0 vs t2      0.006
#>     t1 vs t2      0.006
```
