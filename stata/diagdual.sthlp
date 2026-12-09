{smcl}
{title:diagdual}

{p 4 4 2}{cmd:diagdual} {it:vp fp fn vn}

{p 4 4 2}Orden: verdaderos positivos, falsos positivos, falsos negativos y
verdaderos negativos. Se aceptan enteros no negativos con total entre
1 y 2147483647.

{p 4 4 2}Devuelve sensibilidad, especificidad, VPP, VPN, LR+, LR-, OR e
indice de Youden en {cmd:r(resultados)}. Los intervalos son del 95%:
Clopper-Pearson para las proporciones y log-Wald para la OR si todas las
celdas son positivas. Un denominador nulo produce un valor perdido.

{p 4 4 2}{cmd:. diagdual 11 34 2 294}
{p 4 4 2}{cmd:. matrix list r(resultados)}

