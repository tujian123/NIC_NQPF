* =====================================================================
* Broadband Infrastructure, Urban Productivity, and the Human Capital
* Bottleneck: Evidence from China's Broadband China Pilot
* Stata replication code
* Requirements: Stata 17+, ddml, pystacked, reghdfe, coefplot,
*               winsor2, outreg2 (optional), sum2docx (optional)
* =====================================================================

* Set the Python executable used by pystacked before running:
* set python_exec "C:\path\to\python.exe"

clear all
use data.dta, clear

* ---------------- Descriptive statistics ----------------
xtset id year
gen lnCap = ln(Cap)
gen lnInf = ln(Inf)
gen lnInter = ln(Inter)
gen Fin2 = Fin * Fin
gen Cap2 = lnCap * lnCap
gen Inf2 = lnInf * lnInf
gen Fic2 = Fic * Fic
gen Inter2 = lnInter *lnInter
gen Urb2 = Urb * Urb

summarize npro broadband factor org chain Fin lnCap lnInf Fic lnInter Urb

* ---------------- Baseline: DML (partial linear, random forest) ----------------
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id

set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* ---------------- Robustness: sample, winsorize, fixed effects, policies ----------------
* Exclude first-tier cities and underdeveloped provinces
use data.dta, clear
keep if inlist(year2012,1)
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* 1% and 5% winsorization
use data.dta, clear
xtset id year
winsor2 npro Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2, cuts(1 99) replace
winsor2 npro Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2, cuts(5 95) replace
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* Province-year interaction fixed effects
use data.dta, clear
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id i.year#i.pro
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* Concurrent policies: big data and smart city
use data.dta, clear
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id bigdata smartcity
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* ---------------- Robustness: alternative DML settings ----------------
* Alternative k-folds (3 and 8)
use data.dta, clear
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
set seed 42
ddml init partial, kfolds(3)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

use data.dta, clear
set seed 42
ddml init partial, kfolds(8)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* Alternative learner: lasso
use data.dta, clear
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id 
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(lassocv)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(lassocv)
ddml crossfit
ddml estimate, robust

* Interactive DML model
use data.dta, clear
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2
set seed 42
ddml init interactive, kfolds(5)
ddml E[Y|X,D]: pystacked $Y $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* ---------------- Endogeneity: IV-DML ----------------
* IV1: terrain relief interacted with time trend
use data.dta, clear
gen z = rlds * (year - 2009)
global Y npro
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
global Z z
global D broadband
set seed 42
ddml init iv, kfolds(5)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Z|X]: pystacked $Z $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* IV2: spherical distance from Hangzhou interacted with the policy
use data.dta, clear
gen z = rs * broadband
global Y npro
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
global Z z
global D broadband
set seed 42
ddml init iv, kfolds(5)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Z|X]: pystacked $Z $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* ---------------- Staggered DID and event study ----------------
use data.dta, clear
xtset id year
reghdfe npro broadband Fin lnCap lnInf Fic lnInter Urb, absorb(i.year i.id)
reghdfe npro broadband, absorb(i.year i.id)

* Event-study coefficients relative to one period before treatment
use data.dta, clear
xtset id year
gen pd = year - action
replace pd = -4 if pd <= -4
replace pd = 5 if pd >= 5
forvalues i = 4(-1)1 {
    gen pre`i' = (pd == -`i' & treat == 1)
}
gen current = (pd == 0 & treat == 1)
forvalues j = 1(1)5 {
    gen post`j' = (pd == `j' & treat == 1)
}
drop pre1

* The pre-treatment coefficients should be statistically indistinguishable from zero,
* and the post-treatment coefficients should be positive, consistent with the
* positive baseline estimates reported in the paper.
reghdfe npro pre* current post* Fin lnCap lnInf Fic lnInter Urb, absorb(i.year i.id) vce(robust)

coefplot, baselevels keep(pre* current post*) vertical yline(0, lcolor(edkblue*0.8)) xline(4, lwidth(vthin) lpattern(dash) lcolor(teal)) ylabel(, labsize(*0.75)) xlabel(1 "-4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 "3" 8 "4" 9 "5", labsize(*0.75)) ytitle("Policy dynamic effect", size(small)) xtitle("Years relative to policy", size(small)) addplot(line @b @at) ciopts(lpattern(dash) recast(rcap) msize(medium)) msymbol(circle_hollow) scheme(s1mono)

* Placebo test: random assignment of treatment (1,000 draws)
use data.dta, clear
xtset id year
permute broadband beta=_b[broadband] se=_se[broadband] df=e(df_r), rep(1000) seed(1000) saving("x1.dta"): reghdfe npro broadband Fin lnCap lnInf Fic lnInter Urb, absorb(i.year i.id) vce(robust)
use x1.dta, clear
gen t_value = beta / se
gen p_value = 2 * ttail(df, abs(beta / se))

* ---------------- Mechanisms ----------------

use data.dta, clear
gen lnCap = ln(Cap)
gen lnInf = ln(Inf)
gen lnInter = ln(Inter)
gen Fin2 = Fin * Fin
gen Cap2 = lnCap * lnCap
gen Inf2 = lnInf * lnInf
gen Fic2 = Fic * Fic
gen Inter2 = lnInter *lnInter
gen Urb2 = Urb * Urb
global Y npro 
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id

* factor: factor allocation efficiency
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked factor $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust
est sto i1

set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked factor $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust
est sto i2

* org: restructuring of production organization
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked org $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust
est sto i3

set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked org $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust
est sto i4

* chain: resilience of industrial and supply chains

ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked chain $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust
est sto i5

set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked chain $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust
est sto i6
esttab i1 i2 i3 i4 i5 i6 using MediationResult.rtf, b(%12.4f) se(%12.4f) nogap compress s(N) star(* 0.1 ** 0.05 *** 0.01)

* ---------------- Heterogeneity (repeat for each subsample) ----------------
* resource_city = 0/1; industrial_base = 0/1; envir = 0/1;
* traffic = 0/1; class = 1/2/3/4
use data.dta, clear
keep if inlist(class, 4)
global Y npro
global D broadband
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* ---------------- Further analysis: regional coordination ----------------
* city_rd: national; zx_rd: provincial; yh_city: coastal-inland;
* nb_city: north-south; hhy_city: Hu Huanyong line
use data.dta, clear
global Y city_rd
global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
global D broadband
set seed 42
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

* ---------------- Further analysis: structural dimensions ----------------
* npro1: new-quality laborers; npro2: new-quality objects of labor;
* npro3: new-quality instruments of labor
foreach var in npro1 npro2 npro3 {
    use data.dta, clear
    global Y `var'
    global D broadband
    global X Fin lnCap lnInf Fic lnInter Urb Fin2 Cap2 Inf2 Fic2  Inter2 Urb2 i.year i.id
    set seed 42
    ddml init partial, kfolds(5)
    ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
    ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
    ddml crossfit
    ddml estimate, robust
}
