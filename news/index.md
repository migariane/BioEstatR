# Changelog

## BioEstatR 1.1.0

- `testfriedman`: nueva funcion para el contraste no parametrico de
  Friedman con tres o mas muestras relacionadas (medidas repetidas sobre
  los mismos sujetos). Informa el estadistico de Friedman, el W de
  Kendall como tamano del efecto y, de forma opcional (`postxh = TRUE`),
  las comparaciones por pares con Wilcoxon apareado y correccion de
  Bonferroni. Usada en la pestana **Medias** de la aplicacion
  interactiva Shiny (diseno “Muestras relacionadas”, 3 o mas variables).
- Analisis de supervivencia. Tres nuevas funciones para datos de tiempo
  hasta el evento (con censura):
  - `kaplan_meier`: estimacion no parametrica de la supervivencia y de
    la incidencia acumulada con dos estimadores seleccionables
    (argumento `metodo`): Kaplan-Meier (`"km"`, supervivencia e
    incidencia acumulada) y Aalen-Nelson (`"na"`, incidencia acumulada).
    Incluye la mediana de supervivencia, los intervalos de confianza de
    Greenwood y, con un factor de agrupacion, el contraste de rangos
    logaritmicos (log-rank), ademas de los graficos correspondientes.
  - `tabla_vida`: tabla de vida actuarial por intervalos de tiempo
    (sujetos en riesgo, eventos, censuras, probabilidad condicional de
    evento, supervivencia acumulada, error estandar de Greenwood y tasa
    de incidencia).
  - `rcox`: modelo semiparametrico de riesgos proporcionales de Cox para
    el ajuste multivariable. Devuelve las razones de riesgos (hazard
    ratios) con sus intervalos de confianza, los contrastes globales
    (razon de verosimilitudes, Wald y score), la concordancia (C-index),
    el AIC y el contraste de riesgos proporcionales (residuos de
    Schoenfeld), ademas de las curvas de supervivencia global, ajustada
    o ambas (argumento `plot`).
- Base de datos `osteo`: se incorporan dos variables de tiempo hasta el
  evento, `tiempo_osteo` (tiempo de seguimiento, en anos) y
  `evento_osteo` (indicador de evento), relacionadas con el desarrollo
  de osteoporosis en el cuello del femur. Se corrigen, ademas, dos
  erratas de la documentacion (la variable `sztri` estaba duplicada como
  `szl24`).
- Documentacion: referencias clasicas y de referencia para cada
  procedimiento (Kaplan-Meier, Nelson-Aalen, Greenwood, Mantel, Cox,
  Cutler-Ederer, etc.).
- La dependencia `survival` se incorpora a `Imports`.
- Nueva pestana **Supervivencia** en la aplicacion interactiva Shiny,
  con Kaplan-Meier, Aalen-Nelson, tabla de vida y regresion de Cox (con
  graficos de supervivencia global y ajustada).
- Autoria: Miguel Angel Luque Fernandez pasa a figurar como autor y
  creador (`aut`, `cre`) junto a Pedro Femia Marzo.
- `descriptiva`: incorpora la moda (y su frecuencia) como medida de
  tendencia central de las variables cuantitativas, con indicacion
  cuando la distribucion es multimodal.
- Aplicacion Shiny:
  - Exportacion de graficos (PNG y PDF) en Normalidad, Regresion y
    Supervivencia.
  - Pestana Medias ampliada con opciones no parametricas (Wilcoxon para
    una muestra, dos muestras y muestras relacionadas) y con comparacion
    de mas de dos muestras mediante ANOVA (parametrico) y Kruskal-Wallis
    (no parametrico).

## BioEstatR 1.0.3

- Nuevas funciones de analisis descriptivo:
  - `descriptiva`: rutina global de estadistica descriptiva. Para cada
    variable de un vector o de un data.frame devuelve, segun su
    naturaleza, el tamano muestral valido, los valores faltantes, las
    medidas de tendencia central y de dispersion (incluido el
    coeficiente de variacion), los cuantiles, el rango intercuartilico,
    las medidas de forma, el numero de valores atipicos y,
    opcionalmente, el intervalo de confianza para la media y la prueba
    de normalidad. Admite un factor de agrupacion y variables
    cualitativas, de las que devuelve la tabla de frecuencias absolutas
    y relativas.
  - `forma`: coeficientes de asimetria y curtosis muestrales corregidos
    (insesgados), con sus errores tipicos, el contraste z de
    significacion, la interpretacion cualitativa y la prueba de
    normalidad. Los valores coinciden con `e1071::skewness(type = 2)` y
    `e1071::kurtosis(type = 2)` (definicion de SPSS/Excel).
  - `posicion`: cuantiles configurables (cuartiles, deciles o
    percentiles), rango intercuartilico y deteccion de valores atipicos
    leves y graves por el criterio de Tukey, coherente con
    `boxplot.stats`.
- Documentacion: `osteo` incorpora ejemplos de uso; se corrigen ejemplos
  que faltaban.
- Se elimina de la documentacion la funcion interna `get_msg` (marcada
  como `@noRd`).
- Pruebas de regresion (`testthat`) para las tres funciones nuevas,
  contrastadas contra `e1071`, `t.test`, `quantile`, `IQR` y
  `boxplot.stats`.
- Testeado con distintos ejemplos.

### Aplicacion interactiva (Shiny)

- Nueva pestana **Mis datos** como segunda entrada de la barra superior
  y reordenacion de la navegacion.
- **Prueba t para muestras relacionadas** (medidas repetidas): admite
  medias, desviaciones estandar y correlacion, o directamente la media y
  DE de la diferencia.
- **Estudio de potencia y tamano muestral** (`delta`, `potencia`)
  integrado en las pruebas t de una y dos muestras y de medidas
  repetidas.
- Las pruebas t pueden ejecutarse directamente sobre **variables de un
  `data.frame`** cargado (variable unica, respuesta + factor de grupo, o
  dos variables apareadas).
- Nueva imagen corporativa UGR (logotipo, colores y cabecera) y creditos
  de autoria y coautoria.
- Descarga de informes en Word (`.docx`) y texto (`.txt`) y
  visualizacion del codigo R reproducible.

## BioEstatR 1.0.2

- `tabla2x2`: correccion de bug — el valor de p mostrado para el
  chi-cuadrado sin correccion por continuidad se calculaba a partir del
  estadistico con correccion de Yates.
- `icpexact` (IC exacto de Clopper-Pearson): grados de libertad
  corregidos en el limite inferior (`2*(n-x+1)`); los bordes x=0 y x=n
  pasan a ser bilaterales (alfa/2), consistentes con
  [`stats::binom.test`](https://rdrr.io/r/stats/binom.test.html).
- `icl` (IC exacto de Poisson): el limite superior cuando la suma de
  observaciones es 0 pasa a ser bilateral (alfa/2), consistente con
  [`stats::poisson.test`](https://rdrr.io/r/stats/poisson.test.html).
- `rls`: admite valores faltantes en los vectores de entrada (se
  analizan las parejas completas, coherente con
  [`lm()`](https://rdrr.io/r/stats/lm.html)).
- `rlm`: la tabla descriptiva inicial admite predictores factor.
- `nl`: el modo silencioso (`eco=FALSE`) devuelve valores tambien cuando
  solo se indica `lmax`.
- Pruebas de regresion numerica (testthat) para los procedimientos
  corregidos y los ICs principales, contrastadas contra `binom.test`,
  `prop.test`, `poisson.test`, `lm` y valores de referencia.
- Vignette introductoria actualizada.

## BioEstatR 1.0.1

- Corrección de error en `grpsggp` al manejar escalares en el parámetro
  `se`.
- Actualización de terminología: “multivariable” a “multiple” en
  `rlogitm` y “regresión lineal múltiple” en `rlm`.
- Añadidas referencias cruzadas (`@seealso`) en toda la documentación de
  funciones exportadas.
- Inclusión de referencias científicas (`@references`) para todas las
  funciones exportadas.
- Estructura de pruebas unitarias (`testthat`) para todas las funciones
  exportadas.
- Actualización de la viñeta introductoria.

## BioEstatR 1.0.0

- Versión inicial del paquete.
