set python_exec  C:\Users\94733\AppData\Local\Programs\Python\Python312\python.exe


use 原始数据.dta,clear
//设置面板数据格式
xtset  id2 year
*数据合并
merge m:1 id2 year using npro.dta

drop _merge //删除匹配merge

*删除空缺值
egen ms = rowmiss(_all)
drop if ms

clear
*定义路径
cd "C:\Users\94733\Desktop\双重差分学习\双重机器学习"

//描述性统计
use 原始数据.dta,clear

*设置面板数据
xtset id year
sum
gen ln人力资本存量=ln(人力资本存量)
gen ln基础设施水平1=ln(基础设施水平)
gen ln互联网普及率=ln(互联网普及率)
gen 金融发展程度2=金融发展程度*金融发展程度
gen 人力资本存量2=ln人力资本存量*ln人力资本存量
gen 基础设施水平21=ln基础设施水平*ln基础设施水平
gen 外商投资水平2=外商投资水平*外商投资水平
gen 互联网普及率2=ln互联网普及率*ln互联网普及率
gen 城市化水平2=城市化水平*城市化水平
summarize
sum  npro broadband factor org chain 金融发展程度  人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平
outreg2 using 描述性.doc,replace sum(log) title(Decriptive statistics)

****描述性统计***
sum2docx npro broadband factor org chain 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 using out1.docx,replace stats (N mean(%9.4f) sd(%9.4f) min(%9.4f) max(%9.4f) ) title("表1：描述性统计")

///1.基准回归-控制一次
use 原始数据.dta,clear
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust

///1.基准回归-控制二次
use 原始数据.dta,clear
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust

///1.基准回归-控制二次、双固定
use 原始数据.dta,clear
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust

///稳健性检验
//调整研究样本
clear
use 原始数据.dta, clear
*keep if inlist(city_adj,1) 
keep if inlist(year2012,1)
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust



//1%和5%缩尾处理
clear
use 原始数据.dta,clear
*设置面板数据
xtset id year
*winsor2 npro 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2, cuts(1,99) replace

winsor2 npro 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2, cuts(5,95) replace
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

//考虑省份时间交互
use 原始数据.dta,clear
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id i.year#i.pro
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust

//考虑其他并行政策
use 原始数据.dta,clear
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id  bigdata smartcity
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust



//改变样本分割比例
clear
use 原始数据.dta,clear
sum
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id 
set seed 42 //设定随机种子数
ddml init partial, kfolds(3)
*ddml init partial, kfolds(8)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust


//更换机器学习方法
clear
use 原始数据.dta,clear
global Y npro  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id  
set seed 42 //设定随机种子数
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(lassocv) //拉索回归
ddml E[Y|X]: pystacked $Y $X, type(reg) method(lassocv)
*ddml E[D|X]: pystacked $D $X, type(reg) method(gradboost) //梯度提升
*ddml E[Y|X]: pystacked $Y $X, type(reg) method(gradboost)
*ddml E[D|X]: pystacked $D $X, type(reg) method(nnet) //神经网络
*ddml E[Y|X]: pystacked $Y $X, type(reg) method(nnet)
ddml crossfit
ddml estimate, robust


//交互式模型
clear
use 原始数据.dta,clear
global Y npro 
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 
global D broadband 
set seed 42 
ddml init interactive, kfolds(5)
ddml E[Y|X,D]: pystacked $Y $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

///接下来采用lnteractive model进行估计,这里我们对ATE和ATTE的结果均进行输出
use 原始数据.dta,clear
global Y npro
global D broadband
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
gen fid=_n>2321
ddml init interactive,foldvar(fid)
ddml E[Y|X,D],gen(regy):reg $Y $X
ddml E[D|X],gen(regd):logit $D $X
ddml crossfit
ddml estimate
ddml estimate,atet


//工具变量法-地形起伏度
clear
use 原始数据.dta,clear
gen z= rlds*(year-2009)
global Y npro 
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2  i.year i.id
global Z z
global D broadband
set seed 42 
ddml init iv, kfolds(5)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Z|X]: pystacked $Z $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

//工具变量法-球面距离
clear
use 原始数据.dta,clear
gen z= rs*broadband
global Y npro 
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2  i.year i.id
global Z z
global D broadband
set seed 42 
ddml init iv, kfolds(5)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Z|X]: pystacked $Z $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

//双重差分模型
clear
use 原始数据.dta,clear
xtset id year
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 
//考虑控制变量
reghdfe npro broadband $X ,absorb(i.year i.id)
//不考虑控制变量
reghdfe npro broadband ,absorb(i.year i.id)



/*平行趋势检验*/
clear
use 原始数据.dta,clear
xtset id year
//设置政策时期post
gen pd =year-action  //生成政策时点前后期数

replace pd = -4 if pd<=-4
replace pd = 5 if pd>=5
forvalues i = 4(-1)1{
	gen pre`i' = (pd == -`i' & treat == 1) 
}
*政策发生年份的实验组
gen current = (pd == 0 & treat == 1)
*政策发生后的实验组
forvalues j = 1(1)5{
	gen  post`j' = (pd == `j' & treat == 1)
}
drop pre1   //将政策前第一期作为基准组，很重要！！！
*接下来就是进一步通过直观图形方式，对政策在不同年份之间的动态经济效应进行呈现。
*从图中可以看出，交互项的系数在政策前并不显著异于0（95%的置信区间包含了0值），
*这说明政策时点前处理组和控制组之间不存在显著差异，即满足平行趋势的假设；
*而政策后第一年的系数显著为负，但很快又回到0附近，说明政策在推行后第一年产生了一个显著的负效应，
*但随后又很快消失了

reghdfe npro  pre* current post* 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平,absorb(i.year i.id) vce(robust)
//将这些交互项作为解释变量进行回归


coefplot, baselevels ///
keep(pre* current post*) ///
vertical ///转置图形
yline(0,lcolor(edkblue*0.8)) ///加入y=0这条虚线 
xline(4, lwidth(vthin) lpattern(dash) lcolor(teal)) ///x=3虚线
ylabel(,labsize(*0.75)) xlabel(1 "-4" 2 "-3" 3 "-2" 4 "0" 5 "1" 6 "2" 7 "3" 8 "4" 9 "5" ,labsize(*0.75)) ///刻度标签
ytitle("政策动态效应", size(small)) ///加入Y轴标题,大小small
xtitle("政策实施时点", size(small)) ///加入X轴标题，大小small 
addplot(line @b @at) ///增加点之间的连线
ciopts(lpattern(dash) recast(rcap) msize(medium)) ///CI为虚线上下封口
msymbol(circle_hollow) ///点为空心格式
scheme(s1mono)

/*安慰剂检验*/
clear
use 原始数据.dta,clear
xtset id year
permute broadband beta=_b[broadband] se=_se[broadband] df=e(df_r),rep(1000) seed(1000) saving("x1.dta"): reghdfe npro broadband 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平,absorb(i.year i.id) vce(robust)
use x1.dta
gen t_value=beta/se
gen p_value=2*ttail(df,abs(beta/se))

twoway (scatter p_value beta,msymbol(smcircle_hollow) mcolor(blue)) (kdensity beta,yaxis(2)),xline(0.0117,lcolor(red) lp(dash)) yline(0.1) xlabel(-0.01(0.01)0.02) scheme(s2color)


//机制检验
clear
use 原始数据.dta,clear
global Y factor  //被解释变量
*global Y org
*global Y chain
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust


///异质性分析
clear
use 原始数据.dta,clear
*keep if inlist(resource_city,1)
*keep if inlist(resource_city,0)
*keep if inlist(industrial_base,1) 
*keep if inlist(industrial_base,0) 
*keep if inlist(envir,1)
*keep if inlist(envir,0) 
*keep if inlist(traffic,1)
*keep if inlist(traffic,0) 
*keep if inlist(class,1) 
*keep if inlist(class,2) 
*keep if inlist(class,3) 
keep if inlist(class,4) 
 
global Y npro
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust


///进一步分析-空间协调效应
clear
use 原始数据.dta,clear
global Y city_rd
*global Y zx_rd
*global Y yh_city
*global Y nb_city
*global Y hhy_city
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
global D broadband
set seed 42 
ddml init partial, kfolds(5)
ddml E[D|X]: pystacked $D $X, type(reg) method(rf)
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf)
ddml crossfit
ddml estimate, robust

///进一步分析-结构特征分析
///1.新质劳动者
use 原始数据.dta,clear
global Y npro1  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust

///2.新质劳动对象
use 原始数据.dta,clear
global Y npro2  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust

///3.新质劳动资料
use 原始数据.dta,clear
global Y npro3  //被解释变量
global D broadband //处置变量&解释变量
global X 金融发展程度  ln人力资本存量 ln基础设施水平 外商投资水平 ln互联网普及率 城市化水平 金融发展程度2 人力资本存量2 基础设施水平2 外商投资水平2 互联网普及率2 城市化水平2 i.year i.id
set seed 42 //设定随机种子数
ddml init partial, kfolds(5) //采用五折交叉检验
ddml E[D|X]: pystacked $D $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml E[Y|X]: pystacked $Y $X, type(reg) method(rf) //机器学习采用随机森林算法
ddml crossfit
ddml estimate, robust