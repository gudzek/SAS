/*KOD 1-------------------------------------------------------------*/
/*wczytanie danych oraz narysowanie skumulowanego wykresu słupkowego*/
/*oś X - szerokość płatka, oś Y - liczba występień------------------*/
title 'Analiza dyskryminacji Fishera (1936) Iris';
DATA iris;
	set sashelp.iris;
RUN; 
PROC FREQ data=iris noprint;
   tables petalwidth * species / out=freqout;
RUN;
PROC SGPLOT data=freqout;
   vbar petalwidth / response=count group=species;
   keylegend / location=inside position=ne noborder across=1;
RUN;



