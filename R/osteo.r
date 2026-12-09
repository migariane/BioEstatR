
#' Datos sobre pacientes diabeticos
#'
#' Archivo de datos con informacion sobre variables antropometricas,
#' demograficas y clinicas de un conjunto de 94 pacientes diabeticos, ademas de
#' dos variables de tiempo hasta el evento para el analisis de supervivencia
#' relacionadas con el desarrollo de osteoporosis en el cuello del femur.
#' (Por compatibilidad se omiten acentos y caracteres no anglosajones en la
#' documentacion).
#'
#' @format data frame con 29 variables y 94 casos:
#' \describe{
#'   \item{num}{numero de historia}
#'   \item{edad}{edad del paciente, en anos}
#'   \item{grupo_edad}{categoria de edad del paciente, en anos}
#'   \item{sexo}{sexo del paciente}
#'   \item{peso}{peso del paciente, en kg}
#'   \item{talla}{talla del paciente, en cm}
#'   \item{imc}{indice de masa corporal de Quetelet}
#'   \item{tevol}{tiempo de evolucion de la enfermedad (diabetes), en anos}
#'   \item{tabaco}{variable binaria, indicadora de si el paciente es fumador}
#'   \item{alcohol}{variable categorica, indicadora del consumo de alcohol}
#'   \item{ingca}{variable binaria, indicadora de si el paciente toma suficiente calcio o no}
#'   \item{acfis}{variable binaria, indicadora de la realizacion de actividad fisica regular}
#'   \item{retin}{presencia y gravedad de retinopatia}
#'   \item{nefro}{presencia y gravedad de nefropatia}
#'   \item{neuro}{presencia y gravedad de neuropatia}
#'   \item{hba1c}{porcentaje de hemoglobina glicosilada}
#'   \item{ca}{nivel de calcio, mg/dL}
#'   \item{p}{nivel de fosforo, mg/dL}
#'   \item{cr}{nivel de creatinina, mg/dL}
#'   \item{pthm}{nivel de hormona paratiroidea media, ng/ml}
#'   \item{pthi}{nivel de hormona paratiroidea intacta, pg/ml}
#'   \item{bmdcue}{densidad de masa osea en el cuello del femur}
#'   \item{szl24}{densidad de masa osea tipificada en L2-L4}
#'   \item{sztri}{densidad de masa osea tipificada en el triangulo de Ward}
#'   \item{szcue}{densidad de masa osea tipificada en el cuello del femur}
#'   \item{osteo_cue}{presencia de osteoporosis en el cuello del femur}
#'   \item{osteo_tri}{presencia de osteoporosis en el triangulo de Ward}
#'   \item{tiempo_osteo}{tiempo de seguimiento (anos) hasta el desarrollo de
#'     osteoporosis en el cuello del femur o hasta la censura}
#'   \item{evento_osteo}{indicador de evento: 1 = osteoporosis desarrollada en
#'     el cuello del femur, 0 = censurado}
#' }
#'
#' @details Las variables \code{tiempo_osteo} y \code{evento_osteo} se han
#'   simulado con fines docentes (semilla reproducible) para ilustrar el
#'   analisis de supervivencia. El estado del evento es coherente con el
#'   indicador prevalente \code{osteo_cue}. El tiempo hasta el evento se genera
#'   de modo que el riesgo de osteoporosis aumente con la edad y la HbA1c y
#'   disminuya con el T-score del cuello del femur (\code{szcue}), una
#'   estructura compatible con el modelo de riesgos proporcionales de Cox.
#'
#' @source \url{http://www.ugr.es/local/bioest/osteo.RData}
#' @seealso \code{\link{kaplan_meier}}, \code{\link{tabla_vida}},
#'   \code{\link{rcox}}
#' @examples
#' data(osteo)
#' dim(osteo)
#' head(osteo)
#'
#' # Descriptiva de una variable cuantitativa
#' grps(x = osteo$imc)
#'
#' # Descriptiva del imc segmentada por presencia de osteoporosis
#' grps(x = osteo$imc, f = osteo$osteo_cue, grf = FALSE)
#'
#' # Analisis de supervivencia: tiempo hasta osteoporosis en cuello de femur
#' \dontrun{
#' kaplan_meier(time = osteo$tiempo_osteo, event = osteo$evento_osteo,
#'              group = osteo$sexo)
#' rcox(survival::Surv(tiempo_osteo, evento_osteo) ~ edad + imc, data = osteo)
#' }
"osteo"
