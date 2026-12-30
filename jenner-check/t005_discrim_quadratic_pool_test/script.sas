DATA iris;
	set sashelp.iris;
RUN;
/*KOD 13----------------------------------------------------------------------------------------------*/
title 'Analiza dyskryminacyjna irysów';
title2 'Korzystając z kwadratowej funkcji dyskryminacji';
PROC DISCRIM data=iris outstat=irisstat
             wcov pcov method=normal pool=test
             distance anova manova listerr crosslisterr;
   class Species;
   var SepalLength SepalWidth PetalLength PetalWidth;
RUN;

PROC PRINT data=irisstat;
   title2 'Wyniki analizy dyskryminacji';
RUN;