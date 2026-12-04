# Tabla de vida (actuarial)

Construccion de la tabla de vida actuarial para datos de supervivencia
con censura por intervalos. Para cada intervalo calcula el numero de
sujetos en riesgo, las censuras, las defunciones (eventos), la
probabilidad condicional de evento, la supervivencia acumulada con su
error estandar (Greenwood) y la tasa de incidencia (hazard) del
intervalo.

## Usage

``` r
tabla_vida(
  time,
  event,
  intervalo = NULL,
  grf = TRUE,
  alfa = 0.05,
  conf = 1 - alfa,
  decs = 3
)
```

## Arguments

- time:

  vector numerico: tiempo de seguimiento (o tiempo hasta el evento).

- event:

  vector numerico binario: indicador de evento (1 = evento, 0 =
  censurado).

- intervalo:

  valor real positivo: amplitud de los intervalos de tiempo. Si es NULL
  se elige una amplitud que produce alrededor de 10 intervalos.

- grf:

  valor logico: si grf=TRUE se incluye el grafico de la funcion de
  supervivencia acumulada. Por defecto = TRUE.

- alfa:

  valor real \< 1: error alfa (alternativa al nivel de confianza, en
  tanto por uno). Por defecto = .05.

- conf:

  valor real \< 1: nivel de confianza para el error estandar de la
  supervivencia. Por defecto = 1-alfa.

- decs:

  valor entero: precision decimal para la salida. Por defecto = 3.

## Value

Informe con la tabla de vida actuarial (intervalos, sujetos en riesgo,
eventos, censuras, probabilidad condicional de evento, supervivencia
acumulada, error estandar de Greenwood y tasa de incidencia). Devuelve
de forma invisible un data.frame con la tabla completa.

## References

Cutler, S. J., & Ederer, F. (1958). Maximum utilization of the life
table method in analyzing survival. Journal of Chronic Diseases, 8(6),
699-712.

Chiang, C. L. (1968). Introduction to Stochastic Processes in
Biostatistics. Wiley.

Lee, E. T., & Wang, J. W. (2003). Statistical Methods for Survival Data
Analysis (3rd ed.). Wiley.

Klein, J. P., & Moeschberger, M. L. (2003). Survival Analysis:
Techniques for Censored and Truncated Data (2nd ed.). Springer.

## See also

[`kaplan_meier`](https://migariane.github.io/BioEstatR/reference/kaplan_meier.md),
[`rcox`](https://migariane.github.io/BioEstatR/reference/rcox.md)

## Examples

``` r
data(osteo)
tabla_vida(time = osteo$tiempo_osteo, event = osteo$evento_osteo, grf = FALSE)
#> 
#> Tabla de vida (actuarial) 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#>   Amplitud del intervalo: 3 (10 intervalos)
#> 
#> # Tabla de vida actuarial --- 
#>         intervalo n_inicial censuras eventos n_riesgo     q     p superv    se
#>  [ 0.000,  3.000)        94        0      16     94.0 0.170 0.830  0.830 0.039
#>  [ 3.000,  6.000)        78        0       3     78.0 0.038 0.962  0.798 0.041
#>  [ 6.000,  9.000)        75        2       3     74.0 0.041 0.959  0.766 0.044
#>  [ 9.000, 12.000)        70       10       1     65.0 0.015 0.985  0.754 0.045
#>  [12.000, 15.000)        59        7       0     55.5 0.000 1.000  0.754 0.045
#>  [15.000, 18.000)        52       10       1     47.0 0.021 0.979  0.738 0.046
#>  [18.000, 21.000)        41       10       0     36.0 0.000 1.000  0.738 0.046
#>  [21.000, 24.000)        31       11       0     25.5 0.000 1.000  0.738 0.046
#>  [24.000, 27.000)        20       11       0     14.5 0.000 1.000  0.738 0.046
#>  [27.000, 30.000)         9        9       0      4.5 0.000 1.000  0.738 0.046
#>  ic_inf ic_sup hazard
#>   0.754  0.906  0.057
#>   0.717  0.879  0.013
#>   0.680  0.851  0.014
#>   0.666  0.841  0.005
#>   0.666  0.841  0.000
#>   0.647  0.829  0.007
#>   0.647  0.829  0.000
#>   0.647  0.829  0.000
#>   0.647  0.829  0.000
#>   0.647  0.829  0.000
#> 
#> q: probabilidad condicional de evento en el intervalo; p: probabilidad condicional de supervivencia; superv: supervivencia acumulada S(t); se: error estándar de Greenwood; hazard: tasa de incidencia del intervalo (eventos / personas-tiempo). 

# Con intervalos de 5 anos
tabla_vida(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
           intervalo = 5, grf = FALSE)
#> 
#> Tabla de vida (actuarial) 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#>   Amplitud del intervalo: 5 (6 intervalos)
#> 
#> # Tabla de vida actuarial --- 
#>         intervalo n_inicial censuras eventos n_riesgo     q     p superv    se
#>  [ 0.000,  5.000)        94        0      18     94.0 0.191 0.809  0.809 0.041
#>  [ 5.000, 10.000)        76        8       5     72.0 0.069 0.931  0.752 0.045
#>  [10.000, 15.000)        63       11       0     57.5 0.000 1.000  0.752 0.045
#>  [15.000, 20.000)        52       17       1     43.5 0.023 0.977  0.735 0.047
#>  [20.000, 25.000)        34       18       0     25.0 0.000 1.000  0.735 0.047
#>  [25.000, 30.000)        16       16       0      8.0 0.000 1.000  0.735 0.047
#>  ic_inf ic_sup hazard
#>   0.729  0.888  0.038
#>   0.664  0.840  0.014
#>   0.664  0.840  0.000
#>   0.643  0.827  0.005
#>   0.643  0.827  0.000
#>   0.643  0.827  0.000
#> 
#> q: probabilidad condicional de evento en el intervalo; p: probabilidad condicional de supervivencia; superv: supervivencia acumulada S(t); se: error estándar de Greenwood; hazard: tasa de incidencia del intervalo (eventos / personas-tiempo). 
```
