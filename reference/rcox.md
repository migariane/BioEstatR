# Regresion de riesgos proporcionales de Cox

Ajuste del modelo semiparametrico de riesgos proporcionales de Cox para
el analisis de supervivencia con ajuste multivariable. Devuelve las
razones de riesgos (hazard ratios) con sus intervalos de confianza, los
contrastes globales (razon de verosimilitudes, Wald y score), la
concordancia (C-index), el AIC y el contraste de la hipotesis de riesgos
proporcionales (residuos de Schoenfeld).

## Usage

``` r
rcox(
  f,
  data = NULL,
  pred = NULL,
  grf = TRUE,
  alfa = 0.05,
  conf = 1 - alfa,
  decs = 3
)
```

## Arguments

- f:

  formula: especificacion del modelo con respuesta de supervivencia, ej.
  `survival::Surv(tiempo, evento) ~ x1 + x2`.

- data:

  data.frame: tabla de datos.

- pred:

  data.frame: valores de los regresores para representar las curvas de
  supervivencia ajustadas por el modelo (opcional). Si es NULL se
  representa la supervivencia basal.

- grf:

  valor logico: si grf=TRUE se incluye el grafico de la funcion de
  supervivencia (basal o ajustada a los valores de pred). Por defecto =
  TRUE.

- alfa:

  valor real \< 1: error alfa (alternativa al nivel de confianza, en
  tanto por uno). Por defecto = .05.

- conf:

  valor real \< 1: nivel de confianza para los intervalos de las razones
  de riesgos. Por defecto = 1-alfa.

- decs:

  valor entero: precision decimal para la salida. Por defecto = 3.

## Value

Informe con las razones de riesgos (hazard ratios) ajustadas, los
contrastes globales del modelo, la concordancia, el AIC y el diagnostico
de riesgos proporcionales. Devuelve de forma invisible el objeto
\`coxph\` de la libreria \`survival\`.

## References

Cox, D. R. (1972). Regression models and life-tables. Journal of the
Royal Statistical Society: Series B, 34(2), 187-202.

Cox, D. R. (1975). Partial likelihood. Biometrika, 62(2), 269-276.

Therneau, T. M., & Grambsch, P. M. (2000). Modeling Survival Data:
Extending the Cox Model. Springer.

Kleinbaum, D. G., & Klein, M. (2012). Survival Analysis: A Self-Learning
Text (3rd ed.). Springer.

## See also

[`kaplan_meier`](https://migariane.github.io/BioEstatR/reference/kaplan_meier.md),
[`tabla_vida`](https://migariane.github.io/BioEstatR/reference/tabla_vida.md)

## Examples

``` r
data(osteo)
# Ajuste multivariable: edad e IMC
rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc, data = osteo,
     grf = FALSE)
#> 
#> Regresión de riesgos proporcionales de Cox 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#>   Modelo: survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc
#> 
#> Coeficientes del modelo (razón de riesgos (HR))
#>  Termino Coeficiente    HR HR_inf HR_sup Error_Std      z      sig
#>     edad       0.039 1.039  0.993  1.088     0.023  1.664  = 0.096
#>      imc      -0.215 0.807  0.692  0.941     0.078 -2.743  = 0.006
#> 
#> # Contrastes globales del modelo --- 
#>                 Contraste Chi_cuadrado gl        p
#>  Razón de verosimilitudes        9.531  2  = 0.009
#>                      Wald        8.410  2  = 0.015
#>          Score (log-rank)        8.169  2  = 0.017
#> 
#> # Capacidad predictiva --- 
#>   C-index = 0.656 (se = 0.053)
#>   AIC = 205.027
#> 
#> # Contraste de riesgos proporcionales (Schoenfeld) --- 
#>  Termino Chi_cuadrado gl        p
#>     edad        0.153  1  = 0.696
#>      imc        1.186  1  = 0.276
#>   GLOBAL        1.202  2  = 0.548
#> 

# Curvas de supervivencia ajustadas para dos perfiles de paciente
perfiles <- data.frame(edad = c(25, 50), imc = c(22, 30))
rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc, data = osteo,
     pred = perfiles)
#> 
#> Regresión de riesgos proporcionales de Cox 
#> ----------------------------------------------------------------
#> # Información muestral --- 
#> 
#>   N total:  94 
#>   Eventos:  24 
#>   Censurados:  70 
#>   Modelo: survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc
#> 
#> Coeficientes del modelo (razón de riesgos (HR))
#>  Termino Coeficiente    HR HR_inf HR_sup Error_Std      z      sig
#>     edad       0.039 1.039  0.993  1.088     0.023  1.664  = 0.096
#>      imc      -0.215 0.807  0.692  0.941     0.078 -2.743  = 0.006
#> 
#> # Contrastes globales del modelo --- 
#>                 Contraste Chi_cuadrado gl        p
#>  Razón de verosimilitudes        9.531  2  = 0.009
#>                      Wald        8.410  2  = 0.015
#>          Score (log-rank)        8.169  2  = 0.017
#> 
#> # Capacidad predictiva --- 
#>   C-index = 0.656 (se = 0.053)
#>   AIC = 205.027
#> 
#> # Contraste de riesgos proporcionales (Schoenfeld) --- 
#>  Termino Chi_cuadrado gl        p
#>     edad        0.153  1  = 0.696
#>      imc        1.186  1  = 0.276
#>   GLOBAL        1.202  2  = 0.548
#> 
```
