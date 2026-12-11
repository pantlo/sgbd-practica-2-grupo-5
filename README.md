# diagdual · Práctica II de SGBD

Calcula indicadores diagnósticos e intervalos de confianza a partir de una tabla 2×2. El paquete de R y el comando de Stata reciben los recuentos en el mismo orden y devuelven una matriz numérica.

| | Enfermedad presente | Enfermedad ausente |
|---|---:|---:|
| Prueba positiva | VP | FP |
| Prueba negativa | FN | VN |

## Instalación y uso

Los ejemplos usan la rama `main` del repositorio público.

En una sesión limpia de R:

```r
install.packages("remotes", repos = "https://cloud.r-project.org")
remotes::install_github("pantlo/sgbd-practica-2-grupo-5@main", upgrade = "never")
library(diagdual)
res <- diagdual(vp = 11, fp = 34, fn = 2, vn = 294)
print(round(res, 4))
res["or", "ic_inf"]
try(diagdual(-1, 34, 2, 294))
```

En una sesión limpia de Stata 15.1 o posterior:

```stata
net install diagdual, from("https://raw.githubusercontent.com/pantlo/sgbd-practica-2-grupo-5/main/stata")
diagdual 11 34 2 294
matrix resultados = r(resultados)
display resultados["or", "ic_inf"]
capture noisily diagdual -1 34 2 294
```

La matriz contiene las columnas `estimacion`, `ic_inf` e `ic_sup`. Stata muestra cuatro decimales y conserva la precisión de cálculo en `r(resultados)`. R devuelve la matriz con precisión completa.

## Indicadores

| Fila | Medida | Estimación | IC del 95 % |
|---|---|---|---|
| sens | Sensibilidad | VP / (VP + FN) | Clopper–Pearson |
| esp | Especificidad | VN / (VN + FP) | Clopper–Pearson |
| vpp | Valor predictivo positivo | VP / (VP + FP) | Clopper–Pearson |
| vpn | Valor predictivo negativo | VN / (VN + FN) | Clopper–Pearson |
| lrp | Razón de verosimilitud positiva | Sensibilidad / tasa de falsos positivos | |
| lrn | Razón de verosimilitud negativa | Tasa de falsos negativos / especificidad | |
| or | Odds ratio diagnóstica | (VP × VN) / (FP × FN) | Wald en escala logarítmica |
| youden | Índice de Youden | Sensibilidad + especificidad − 1 | |

La sensibilidad y especificidad condicionan en el estado real. Los valores predictivos condicionan en el resultado de la prueba y dependen de la prevalencia. LR+ y LR− multiplican las odds previas de enfermedad para obtener las odds posteriores tras un resultado positivo o negativo, respectivamente. Una OR superior a uno refleja asociación diagnóstica positiva. Youden varía entre −1 y 1 y vale cero cuando sensibilidad y tasa de falsos positivos coinciden.

Clopper–Pearson mantiene al menos la cobertura nominal bajo el modelo binomial, incluso con denominadores pequeños o proporciones de 0 o 1, a costa de intervalos conservadores. Se invierten las colas binomiales mediante cuantiles beta. Para la OR, se calcula `exp(log(OR) ± 1.959964 × sqrt(1/VP + 1/FP + 1/FN + 1/VN))`, usando el cuantil normal completo en el código. Es una aproximación reproducible cuya cobertura puede ser peor con celdas escasas.

## Validación de entradas

Cada recuento debe ser un escalar numérico finito, entero y no negativo. El total debe estar entre 1 y 2 147 483 647. Un denominador nulo produce `NA` en R y `.` en Stata. Este convenio también se aplica a los cocientes que tenderían a infinito. Una OR de cero puede conservarse si el denominador es positivo. Con alguna celda nula se omite su intervalo de Wald porque el logaritmo o su error estándar deja de ser finito. No se suman pseudorrecuentos.

## Reproducción de las pruebas

Ejecuta ambos scripts desde el mismo directorio después de instalar las dos implementaciones. El orden permite que Stata lea el CSV de R y compare valores y ausencias.

```r
source("Grupo5_comprobacion.R")
```

```stata
do Grupo5_comprobacion.do
```

Se probaron seis tablas válidas y ocho entradas erróneas. R y Stata coincidieron al cuarto decimal en las 48 filas de resultados. La validación independiente empleó `stats::binom.test` para proporciones e intervalos, un modelo logístico binomial agrupado con `confint.default` para la OR e intervalo, y las identidades directas para las dos LR y Youden. En el caso común se obtuvo sensibilidad 0.8462, especificidad 0.8963, VPP 0.2444, VPN 0.9932, LR+ 8.1629, LR− 0.1716, OR 47.5588 y Youden 0.7425.

### Comparación de resultados en el caso clínico común ($VP=11, FP=34, FN=2, VN=294$)

| Indicador | R (Estimación) | Stata (Estimación) | R (IC 95 %) | Stata (IC 95 %) | Coincidencia |
|---|---:|---:|---|---|---|
| **Sensibilidad (`sens`)** | 0.8462 | 0.8462 | [0.5455, 0.9808] | [0.5455, 0.9808] | Exacta (4 dec.) |
| **Especificidad (`esp`)** | 0.8963 | 0.8963 | [0.8582, 0.9271] | [0.8582, 0.9271] | Exacta (4 dec.) |
| **VPP (`vpp`)** | 0.2444 | 0.2444 | [0.1288, 0.3954] | [0.1288, 0.3954] | Exacta (4 dec.) |
| **VPN (`vpn`)** | 0.9932 | 0.9932 | [0.9758, 0.9992] | [0.9758, 0.9992] | Exacta (4 dec.) |
| **LR+ (`lrp`)** | 8.1629 | 8.1629 | — | — | Exacta (4 dec.) |
| **LR− (`lrn`)** | 0.1716 | 0.1716 | — | — | Exacta (4 dec.) |
| **Odds Ratio (`or`)** | 47.5588 | 47.5588 | [10.1155, 223.6026] | [10.1155, 223.6026] | Exacta (4 dec.) |
| **Índice de Youden (`youden`)** | 0.7425 | 0.7425 | — | — | Exacta (4 dec.) |

## Archivos y desarrollo

- `DESCRIPTION`, `NAMESPACE`, `R/` y `man/` contienen el paquete de R.
- `stata/` contiene el programa, ayuda y ficheros de instalación por red de Stata.
- `validacion/` contiene los guiones reproducibles del Grupo 5.

El código de las dos implementaciones y las pruebas se mantienen en el mismo repositorio para que cada revisión pueda validarse con los mismos datos. La atribución individual debe corresponder al historial de contribuciones efectivamente realizadas.

### Equipo y control de versiones (Grupo 5)

- **Integrantes:** Lucrezia Galli, Marta Arias Mosquera, Yuliya Sahanyuk, Manuel Suárez Sánchez y David González Martín.
- **Gestión del repositorio:** Proyecto alojado en GitHub bajo la rama `main`, donde se centralizan el paquete de R, el comando de Stata, los scripts de validación cruzada y las revisiones de documentación.

## Referencias

- [R: prueba binomial exacta e intervalo Clopper–Pearson](https://www.stat.ethz.ch/R-manual/R-devel/library/stats/html/binom.test.html).
- [R: modelos lineales generalizados](https://www.stat.ethz.ch/R-manual/R-devel/library/stats/html/glm.html).
- [epitools: odds ratio con intervalo normal de Wald](https://cran.rstudio.org/web/packages/epitools/epitools.pdf#page=35).

