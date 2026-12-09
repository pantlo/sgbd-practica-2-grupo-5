*! version 0.1.0
program define diagdual, rclass
    version 15.1
    args vp fp fn vn extra
    if "`extra'" != "" {
        display as error "Uso: diagdual vp fp fn vn"
        exit 198
    }
    foreach name in vp fp fn vn {
        capture confirm number ``name''
        if _rc {
            display as error "Se requieren cuatro recuentos numericos."
            exit 198
        }
        if missing(``name'') | ``name'' < 0 | floor(``name'') != ``name'' {
            display as error "Los recuentos deben ser enteros no negativos."
            exit 198
        }
    }
    if !inrange(`vp' + `fp' + `fn' + `vn', 1, 2147483647) {
        display as error "La suma debe estar entre 1 y 2147483647."
        exit 198
    }
    tempname results x n
    matrix `results' = J(8, 3, .)
    matrix rownames `results' = sens esp vpp vpn lrp lrn or youden
    matrix colnames `results' = estimacion ic_inf ic_sup
    forvalues i = 1/4 {
        scalar `x' = cond(inlist(`i', 1, 3), `vp', `vn')
        scalar `n' = `x' + cond(inlist(`i', 1, 4), `fn', `fp')
        if `n' > 0 {
            matrix `results'[`i', 1] = `x' / `n'
            matrix `results'[`i', 2] = cond(`x' == 0, 0, invibeta(`x', `n' - `x' + 1, .025))
            matrix `results'[`i', 3] = cond(`x' == `n', 1, invibeta(`x' + 1, `n' - `x', .975))
        }
    }
    matrix `results'[5, 1] = `results'[1, 1] / (`fp' / (`fp' + `vn'))
    matrix `results'[6, 1] = (`fn' / (`vp' + `fn')) / `results'[2, 1]
    matrix `results'[7, 1] = (`vp' * `vn') / (`fp' * `fn')
    if min(`vp', `fp', `fn', `vn') > 0 {
        tempname margin
        scalar `margin' = invnormal(.975) * sqrt(1/`vp' + 1/`fp' + 1/`fn' + 1/`vn')
        matrix `results'[7, 2] = exp(ln(`results'[7, 1]) - `margin')
        matrix `results'[7, 3] = exp(ln(`results'[7, 1]) + `margin')
    }
    matrix `results'[8, 1] = `results'[1, 1] + `results'[2, 1] - 1
    matrix list `results', format(%12.4f) noheader
    return matrix resultados = `results'
end

