# BioEstatR · Interfaz grafica para estudiantes

Aplicacion Shiny que permite usar las funciones del paquete **BioEstatR** sin
escribir codigo. Pensada para estudiantes de Bioestadistica (Facultad de
Medicina, Universidad de Granada).

## Acceso directo (sin instalar nada)

**https://watzile.shinyapps.io/bioestatr/**

Los estudiantes pueden abrirla desde cualquier navegador, sin R ni RStudio.

## Como abrirla en local

La aplicacion es un script de R/Shiny, por lo que funciona igual en **macOS** y en **Windows**.
Solo necesitas instalar R (y opcionalmente RStudio) y lanzar la app.

### En macOS

1. Instala R desde <https://cran.r-project.org/> (y opcionalmente RStudio desde <https://posit.co/download/rstudio-desktop/>).
2. Abre Terminal (o RStudio) y ejecuta:

```r
# 1. Instalar el paquete BioEstatR (si no esta instalado)
remotes::install_github("migariane/BioEstatR")

# 2. Instalar Shiny (si no esta instalado)
install.packages("shiny")

# 3. Lanzar la aplicacion (ajusta la ruta a donde clonaste el proyecto)
shiny::runApp("Scripts/BioEstatR/shiny")
```

3. Se abrira en tu navegador predeterminado en `http://127.0.0.1:XXXX`.

### En Windows

1. Instala R desde <https://cran.r-project.org/> (y opcionalmente RStudio).
2. Abre RStudio (o Rgui / PowerShell) y ejecuta:

```r
# 1. Instalar el paquete BioEstatR (si no esta instalado)
remotes::install_github("migariane/BioEstatR")

# 2. Instalar Shiny (si no esta instalado)
install.packages("shiny")

# 3. Lanzar la aplicacion (ajusta la ruta a donde clonaste el proyecto)
shiny::runApp("Scripts/BioEstatR/shiny")
```

3. Se abrira en tu navegador predeterminado en `http://127.0.0.1:XXXX`.

> Nota: en RStudio tambien puedes abrir `app.R` y pulsar el boton **Run App**. La ruta de `runApp` es relativa al directorio de trabajo; usa `setwd()` si es necesario o indica la ruta absoluta.

## Pestanas

| Pestana | Funciones | Para que sirve |
| --- | --- | --- |
| Inicio | — | Introduccion y guia de uso |
| Descriptiva | `descriptiva`, `freq` | Resumen de variables y tabla de frecuencias |
| Normalidad | `testnormal` | Shapiro-Wilk + histograma y QQ-plot |
| Medias | `testt`, `testwx`, ANOVA, Kruskal-Wallis | t de Student (una, dos y relacionadas), no parametricos (Wilcoxon/Mann-Whitney) y comparacion de mas de dos muestras (ANOVA / Kruskal-Wallis) |
| Intervalos | `icm`, `icp` | IC para media y proporcion |
| Tablas 2x2 | `tabla2x2` | Chi-cuadrado, OR, RR (transversal o casos-controles) |
| Tablas RxC | `tablarxc`, `fisher.test` | Tablas de contingencia RxC desde datos agrupados (rejilla editable de frecuencias) o desde dos variables del dataset. Si el chi-cuadrado no es valido, se anade el test exacto de Fisher |
| McNemar | `testmcnemar` | Datos apareados |
| Regresion | `rls`, `rlm`, `rlogits` | Lineal simple, multiple y logistica. `rls` y `rlogits` incluyen grafico (dispersion + recta, y curva ROC con AUC) |
| Supervivencia | `kaplan_meier`, `tabla_vida`, `rcox` | Kaplan-Meier (con Nelson-Aalen y log-rank), tabla de vida actuarial y regresion de Cox multivariable |
| Tamano muestral | `nm`, `np` | n necesario para media o proporcion (desde muestra piloto o desde el dataset) |
| Mis datos | — | Cargar CSV / Excel o usar el dataset `osteo` |
| Ayuda | — | Conceptos basicos de inferencia |

## Detalles de uso

- **Codigo R en cada resultado.** Cada analisis tiene un desplegable
  *Ver el codigo R equivalente* para que el estudiante aprenda la instruccion
  que produce ese resultado y pueda reproducirlo en un script.
- **Datos.** Por defecto usa `osteo` (94 pacientes, 29 variables) incluido en el
  paquete BioEstatR. Es un dataset de muestra de pacientes de medicina interna
  con variables como edad, sexo, peso, talla, IMC, hábitos tabáquicos y alcohólicos,
  así como indicadores clínicos (creatinina, hemoglobina A1c, calcio, etc.) y dos
  variables de tiempo hasta el evento (`tiempo_osteo`, `evento_osteo`) para el
  análisis de supervivencia. En
  *Mis datos* puede subir un CSV o Excel con sus propios datos.
- **Ficheros Excel.** La aplicacion lee `.xlsx` y `.xls` con el paquete `readxl`
  (incluido en el despliegue). Las columnas de texto se convierten
  automaticamente en factores para que funcionen las tablas de contingencia y la
  regresion logistica.
- **Tamano muestral.** `nm` y `np` aceptan ahora dos modos de entrada:
  - **Media (`nm`)**: desde una variable numerica del dataset (muestra piloto) **o** introduciendo manualmente la desviacion tipica (sigma), el tamano de la muestra piloto y la precision deseada.
  - **Proporcion (`np`)**: introduciendo manualmente casos y n de la muestra piloto **o** seleccionando una variable binaria del dataset y su categoria "exito", a partir de la cual se calculan los casos y n automaticamente.
  - `nm` y `np` requieren una *muestra piloto* (necesitan estimar la variabilidad).
- **Regresion.** `rls` muestra un diagrama de dispersion con la recta de regresion y su intervalo de confianza; `rlogits` muestra la curva ROC con el AUC.

## Logotipo y enlace al libro

- **Logotipo:** la imagen se carga desde `www/logo-ugr.png`. Sustituye ese fichero por tu propio logotipo (mismo nombre de fichero) para actualizarlo en la cabecera y en la barra de navegacion.
- **Enlace al libro (en el nombre del autor):** en la cabecera de la app el nombre del autor enlaza con https://migariane.github.io/MatematicaEstadisticaMedicinaR/

## Descargar informes

Cada analisis tiene dos botones de descarga:

- **Descargar informe** — genera un `.docx` (Word) con el informe y el codigo R.
- **Texto (.txt)** — version en texto plano.

El fichero se nombra con la pestana y la fecha, por ejemplo
`BioEstatR_reg_20261122_2318.docx`, para que los estudiantes lo adjunten
facilmente a sus practicas.

## Despliegue en shinyapps.io

La aplicacion esta desplegada en `https://watzile.shinyapps.io/bioestatr/`.

Para volver a desplegar tras un cambio:

```r
rsconnect::deployApp("Scripts/BioEstatR/shiny", appName = "bioestatr")
```

**Nota importante:** BioEstatR no esta en CRAN, por lo que shinyapps.io no
puede instalarlo por si solo. La carpeta `BioEstatR_pkg/` incluye el tarball
`BioEstatR_1.1.0.tar.gz` y `app.R` lo instala al arrancar si falta. Si publica
una nueva version del paquete, regenere el tarball y sustituyalo:

```bash
cd Scripts/BioEstatR && R CMD build . --no-build-vignettes --no-manual
cp BioEstatR_<version>.tar.gz shiny/BioEstatR_pkg/
```

## Notas tecnicas

- Las funciones de BioEstatR imprimen informes con `cat()`, por lo que la
  aplicacion captura la salida por consola (`capture.output`) y la muestra como
  texto. Los `warning` se recogen y se anaden al final del informe.
- El grafico de normalidad usa graficos base de R, de modo que solo se necesita
  el paquete `shiny` ademas de `BioEstatR`.
