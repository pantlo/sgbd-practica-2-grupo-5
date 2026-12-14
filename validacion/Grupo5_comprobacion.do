* Practica II SGBD. Grupo 5. Integrantes: 
* Lucrezia Galli	(lugalli-blip)
* Marta Arias Mosquera	(maaria15-beep)
* Yuliya Sahanyuk	(yulia513)
* David González Martín	(pantlo)

* El orden de los recuentos es VP, FP, FN, VN.
version 15.1
set more off
tempname archivo resultados
file open `archivo' using "resultados_stata.csv", write replace text
file write `archivo' "caso,indicador,estimacion,ic_inf,ic_sup" _n
local clinico "11 34 2 294"
local equilibrado "10 10 10 10"
local sin_fp "11 0 2 294"
local sin_enfermos "0 34 0 294"
local perfecto "11 0 0 294"
local or_cero "0 3 5 6"
foreach caso in clinico equilibrado sin_fp sin_enfermos perfecto or_cero {
    display as text "Caso `caso' (VP FP FN VN): ``caso''"
    diagdual ``caso''
    matrix `resultados' = r(resultados)
    local i = 0
    foreach indicador in sens esp vpp vpn lrp lrn or youden {
        local ++i
        file write `archivo' "`caso',`indicador'"
        forvalues j = 1/3 {
            file write `archivo' "," %12.4f (`resultados'[`i',`j'])
        }
        file write `archivo' _n
    }
}
file close `archivo'

foreach tabla in "0 0 0 0" "-1 34 2 294" "1.5 34 2 294" ". 34 2 294" ///
        "Inf 34 2 294" "x 34 2 294" "1 2 3" "2147483647 1 0 0" {
    display as text "Error controlado esperado: `tabla'"
    capture noisily diagdual `tabla'
    local error = _rc
    assert `error' == 198
}

capture confirm file "resultados_r.csv"
if _rc {
    display as error "Ejecute primero Grupo5_comprobacion.R en este directorio."
    exit 601
}
preserve
quietly import delimited using "resultados_r.csv", clear
rename (estimacion ic_inf ic_sup) (estimacion_r ic_inf_r ic_sup_r)
tempfile referencia
quietly save `referencia'
quietly import delimited using "resultados_stata.csv", clear
quietly merge 1:1 caso indicador using `referencia', assert(match) nogen
assert _N == 48
foreach columna in estimacion ic_inf ic_sup {
    assert missing(`columna') == missing(`columna'_r)
    assert abs(`columna' - `columna'_r) < 0.00005 if !missing(`columna')
}
restore
display as result "Validacion Stata completada. Coincidencia con R a cuatro decimales."

