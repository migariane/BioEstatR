# Analisis de supervivencia de Kaplan-Meier (con Nelson-Aalen)

Estimacion no parametrica de la funcion de supervivencia por el metodo
de Kaplan-Meier y de la incidencia acumulada a partir del riesgo
acumulado de Nelson-Aalen. Incluye la mediana de supervivencia, los
intervalos de confianza (Greenwood) y, si se indica un factor de
agrupacion, el contraste de rangos logaritmicos (log-rank).

## Usage

``` r
kaplan_meier(
  time,
  event,
  group = NULL,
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
  estima una curva de supervivencia por grupo y se calcula el log-rank.

- grf:

  valor logico: si grf=TRUE se incluyen los graficos de la funcion de
  supervivencia y de la incidencia acumulada. Por defecto = TRUE.

- alfa:

  valor real \< 1: error alfa (alternativa al nivel de confianza, en
  tanto por uno). Por defecto = .05.

- conf:

  valor real \< 1: nivel de confianza para los intervalos. Por defecto =
  1-alfa.

- decs:

  valor entero: precision decimal para la salida. Por defecto = 3.

## Value

Informe con la tabla de supervivencia (tiempo, riesgo, eventos, funcion
de supervivencia de Kaplan-Meier, error estandar de Greenwood, riesgo
acumulado de Nelson-Aalen e incidencia acumulada), la mediana de
supervivencia y, si procede, el contraste log-rank. Devuelve de forma
invisible el objeto \`survfit\` de la libreria \`survival\`.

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
# Kaplan-Meier global (supervivencia e incidencia acumulada)
kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo, grf = FALSE)
#> 
#> Análisis de supervivencia de Kaplan-Meier (con Nelson-Aalen) 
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
#> # Tabla de supervivencia (Kaplan-Meier y Nelson-Aalen) --- 
#>  tiempo riesgo eventos censuras superv    ee ic_inf ic_sup na_cum inc_acum
#>     1.0     94       8        0  0.915 0.029  0.860  0.973  0.085    0.085
#>     1.1     86       1        0  0.904 0.030  0.847  0.966  0.097    0.096
#>     1.6     85       1        0  0.894 0.032  0.833  0.958  0.108    0.106
#>     1.8     84       3        0  0.862 0.036  0.795  0.934  0.144    0.138
#>     2.0     81       1        0  0.851 0.037  0.782  0.926  0.157    0.149
#>     2.1     80       1        0  0.840 0.038  0.770  0.918  0.169    0.160
#>     2.9     79       1        0  0.830 0.039  0.757  0.909  0.182    0.170
#>     3.4     78       1        0  0.819 0.040  0.745  0.901  0.195    0.181
#>     4.2     77       1        0  0.809 0.041  0.733  0.892  0.208    0.191
#>     5.8     76       1        0  0.798 0.041  0.721  0.883  0.221    0.202
#>     6.0     75       1        0  0.787 0.042  0.709  0.874  0.234    0.213
#>     6.4     74       1        0  0.777 0.043  0.697  0.866  0.248    0.223
#>     8.5     73       1        0  0.766 0.044  0.685  0.857  0.261    0.234
#>     9.6     66       1        7  0.754 0.045  0.672  0.847  0.276    0.246
#>    17.0     45       1       19  0.738 0.047  0.652  0.835  0.299    0.262
#> 

# Comparacion de curvas por sexo (log-rank)
kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
             group = osteo$sexo)
#> 
#> Análisis de supervivencia de Kaplan-Meier (con Nelson-Aalen) 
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
#> # Tabla de supervivencia (Kaplan-Meier y Nelson-Aalen) --- 
#>  tiempo riesgo eventos censuras superv    ee ic_inf ic_sup na_cum inc_acum
#>     1.0     45       3        0  0.933 0.037  0.863  1.000  0.067    0.067
#>     1.1     42       1        0  0.911 0.042  0.832  0.998  0.090    0.089
#>     1.6     41       1        0  0.889 0.047  0.802  0.986  0.115    0.111
#>     1.8     40       3        0  0.822 0.057  0.718  0.942  0.190    0.178
#>     3.4     37       1        0  0.800 0.060  0.691  0.926  0.217    0.200
#>     6.0     36       1        0  0.778 0.062  0.665  0.909  0.245    0.222
#>     9.6     31       1        4  0.753 0.065  0.636  0.891  0.277    0.247
#>    17.0     20       1       10  0.715 0.072  0.587  0.870  0.327    0.285
#>     1.0     49       5        0  0.898 0.043  0.817  0.987  0.102    0.102
#>     2.0     44       1        0  0.878 0.047  0.790  0.974  0.125    0.122
#>     2.1     43       1        0  0.857 0.050  0.765  0.961  0.148    0.143
#>     2.9     42       1        0  0.837 0.053  0.739  0.947  0.172    0.163
#>     4.2     41       1        0  0.816 0.055  0.715  0.932  0.196    0.184
#>     5.8     40       1        0  0.796 0.058  0.691  0.917  0.221    0.204
#>     6.4     39       1        0  0.776 0.060  0.667  0.902  0.247    0.224
#>     8.5     38       1        0  0.755 0.061  0.644  0.886  0.273    0.245
#>   grupo
#>  Hombre
#>  Hombre
#>  Hombre
#>  Hombre
#>  Hombre
#>  Hombre
#>  Hombre
#>  Hombre
#>   Mujer
#>   Mujer
#>   Mujer
#>   Mujer
#>   Mujer
#>   Mujer
#>   Mujer
#>   Mujer
#> 
#> Warning: Using `size` aesthetic for lines was deprecated in ggplot2 3.4.0.
#> ℹ Please use `linewidth` instead.
#> ℹ The deprecated feature was likely used in the BioEstatR package.
#>   Please report the issue to the authors.

```
