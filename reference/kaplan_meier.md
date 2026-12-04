# Analisis de supervivencia no parametrico (Kaplan-Meier o Aalen-Nelson)

Estimacion no parametrica de la funcion de supervivencia y de la
incidencia acumulada para datos de tiempo hasta el evento con censura.
Admite dos estimadores, seleccionables con el argumento `metodo`:

- `"km"` (Kaplan-Meier): estima la funcion de supervivencia S(t) y la
  incidencia acumulada F(t) = 1 - S(t).

- `"na"` (Aalen-Nelson): estima el riesgo acumulado H(t) y la incidencia
  acumulada F(t) = 1 - exp(-H(t)).

Incluye la mediana de supervivencia, los intervalos de confianza y, si
se indica un factor de agrupacion, el contraste de rangos logaritmicos
(log-rank).

## Usage

``` r
kaplan_meier(
  time,
  event,
  group = NULL,
  metodo = "km",
  figura = "supervivencia",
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

- group:

  factor o vector: variable de agrupacion (opcional). Si se indica, se
  estima una curva por grupo y se calcula el log-rank.

- metodo:

  cadena: estimador no parametrico. `"km"` para Kaplan-Meier
  (supervivencia e incidencia acumulada) o `"na"` para Aalen-Nelson
  (incidencia acumulada). Por defecto = "km".

- figura:

  cadena: que representa el grafico para Kaplan-Meier. `"supervivencia"`
  para la funcion de supervivencia S(t) o `"incidencia"` para la
  incidencia acumulada F(t) = 1 - S(t). Solo afecta a `metodo = "km"`.
  Por defecto = "supervivencia".

- grf:

  valor logico: si grf=TRUE se incluyen los graficos. Por defecto =
  TRUE.

- alfa:

  valor real \< 1: error alfa (alternativa al nivel de confianza, en
  tanto por uno). Por defecto = .05.

- conf:

  valor real \< 1: nivel de confianza para los intervalos. Por defecto =
  1-alfa.

- decs:

  valor entero: precision decimal para la salida. Por defecto = 3.

## Value

Informe con la tabla de supervivencia o de incidencia acumulada, la
mediana de supervivencia y, si procede, el contraste log-rank. Devuelve
de forma invisible el objeto \`survfit\` de la libreria \`survival\`.

## References

Kaplan, E. L., & Meier, P. (1958). Nonparametric estimation from
incomplete observations. Journal of the American Statistical
Association, 53(282), 457-481.

Nelson, W. (1969). Hazard plotting for incomplete failure data. Journal
of Quality Technology, 1(1), 27-52.

Aalen, O. (1978). Nonparametric inference for a family of counting
processes. The Annals of Statistics, 6(4), 701-726.

Greenwood, M. (1926). The natural duration of cancer. Reports on Public
Health and Medical Subjects, 33, 1-26.

Mantel, N. (1966). Evaluation of survival data and two new rank order
statistics arising in its consideration. Cancer Chemotherapy Reports,
50(3), 163-170.

## See also

[`tabla_vida`](https://migariane.github.io/BioEstatR/reference/tabla_vida.md),
[`rcox`](https://migariane.github.io/BioEstatR/reference/rcox.md)

## Examples

``` r
data(osteo)
# Estimador de Kaplan-Meier (supervivencia e incidencia acumulada)
kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo, grf = FALSE)
#> 
#> Análisis de supervivencia de Kaplan-Meier 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#> 
#> # Mediana de supervivencia --- 
#>   Mediana de supervivencia: No alcanzada
#> 
#> # Tabla de supervivencia (Kaplan-Meier) --- 
#>  tiempo riesgo eventos censuras superv    ee ic_inf ic_sup inc_acum
#>     1.0     94       8        0  0.915 0.029  0.860  0.973    0.085
#>     1.1     86       1        0  0.904 0.030  0.847  0.966    0.096
#>     1.6     85       1        0  0.894 0.032  0.833  0.958    0.106
#>     1.8     84       3        0  0.862 0.036  0.795  0.934    0.138
#>     2.0     81       1        0  0.851 0.037  0.782  0.926    0.149
#>     2.1     80       1        0  0.840 0.038  0.770  0.918    0.160
#>     2.9     79       1        0  0.830 0.039  0.757  0.909    0.170
#>     3.4     78       1        0  0.819 0.040  0.745  0.901    0.181
#>     4.2     77       1        0  0.809 0.041  0.733  0.892    0.191
#>     5.8     76       1        0  0.798 0.041  0.721  0.883    0.202
#>     6.0     75       1        0  0.787 0.042  0.709  0.874    0.213
#>     6.4     74       1        0  0.777 0.043  0.697  0.866    0.223
#>     8.5     73       1        0  0.766 0.044  0.685  0.857    0.234
#>     9.6     66       1        7  0.754 0.045  0.672  0.847    0.246
#>    17.0     45       1       19  0.738 0.047  0.652  0.835    0.262
#> 

# Estimador de Aalen-Nelson (incidencia acumulada)
kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
             metodo = "na", grf = FALSE)
#> 
#> Análisis de supervivencia de Aalen-Nelson (incidencia acumulada) 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#> 
#> # Mediana de supervivencia --- 
#>   Mediana de supervivencia: No alcanzada
#> 
#> # Tabla de Aalen-Nelson (incidencia acumulada) --- 
#>  tiempo riesgo eventos censuras riesgo_acum    ee ic_inf ic_sup inc_acum
#>     1.0     94       8        0       0.085 0.030  0.026  0.144    0.082
#>     1.1     86       1        0       0.097 0.032  0.034  0.160    0.092
#>     1.6     85       1        0       0.108 0.034  0.041  0.176    0.103
#>     1.8     84       3        0       0.144 0.040  0.066  0.223    0.134
#>     2.0     81       1        0       0.157 0.042  0.074  0.239    0.145
#>     2.1     80       1        0       0.169 0.044  0.083  0.255    0.156
#>     2.9     79       1        0       0.182 0.046  0.092  0.271    0.166
#>     3.4     78       1        0       0.195 0.047  0.102  0.287    0.177
#>     4.2     77       1        0       0.208 0.049  0.111  0.304    0.187
#>     5.8     76       1        0       0.221 0.051  0.121  0.320    0.198
#>     6.0     75       1        0       0.234 0.053  0.131  0.337    0.209
#>     6.4     74       1        0       0.248 0.054  0.141  0.354    0.219
#>     8.5     73       1        0       0.261 0.056  0.152  0.371    0.230
#>     9.6     66       1        7       0.276 0.058  0.163  0.390    0.241
#>    17.0     45       1       19       0.299 0.062  0.177  0.420    0.258
#> 

# Comparacion de curvas por sexo (log-rank)
kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
             group = osteo$sexo, grf = FALSE)
#> 
#> Análisis de supervivencia de Kaplan-Meier 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#> 
#> # Distribución por grupo --- 
#> group
#> Hombre  Mujer 
#>     45     49 
#> 
#> # Contraste de rangos logarítmicos (log-rank) --- 
#>   Chi-cuadrado = 0.066, gl = 1, p = 0.797
#> 
#> # Mediana de supervivencia --- 
#>   grupo      mediana
#>  Hombre No alcanzada
#>   Mujer No alcanzada
#> 
#> # Tabla de supervivencia (Kaplan-Meier) --- 
#>  tiempo riesgo eventos censuras superv    ee ic_inf ic_sup inc_acum  grupo
#>     1.0     45       3        0  0.933 0.037  0.863  1.000    0.067 Hombre
#>     1.1     42       1        0  0.911 0.042  0.832  0.998    0.089 Hombre
#>     1.6     41       1        0  0.889 0.047  0.802  0.986    0.111 Hombre
#>     1.8     40       3        0  0.822 0.057  0.718  0.942    0.178 Hombre
#>     3.4     37       1        0  0.800 0.060  0.691  0.926    0.200 Hombre
#>     6.0     36       1        0  0.778 0.062  0.665  0.909    0.222 Hombre
#>     9.6     31       1        4  0.753 0.065  0.636  0.891    0.247 Hombre
#>    17.0     20       1       10  0.715 0.072  0.587  0.870    0.285 Hombre
#>     1.0     49       5        0  0.898 0.043  0.817  0.987    0.102  Mujer
#>     2.0     44       1        0  0.878 0.047  0.790  0.974    0.122  Mujer
#>     2.1     43       1        0  0.857 0.050  0.765  0.961    0.143  Mujer
#>     2.9     42       1        0  0.837 0.053  0.739  0.947    0.163  Mujer
#>     4.2     41       1        0  0.816 0.055  0.715  0.932    0.184  Mujer
#>     5.8     40       1        0  0.796 0.058  0.691  0.917    0.204  Mujer
#>     6.4     39       1        0  0.776 0.060  0.667  0.902    0.224  Mujer
#>     8.5     38       1        0  0.755 0.061  0.644  0.886    0.245  Mujer
#> 
```
