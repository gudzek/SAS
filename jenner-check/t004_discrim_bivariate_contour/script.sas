DATA iris;
	set sashelp.iris;
RUN;
/*KOD 8----------------------------------------------------------------*/
/*tworzymy zbiór danych potrzebny później do narysowania wykresu-------*/
/*oraz makra rysujące wykresy konturowe 
	>contden   - estymowanej funkcji gęstości
	>contprob  - prawdopodobieństwa a posteriori
	>contclass - wyników klasyfikacji------------------------------*/
DATA plotdata;
   do PetalLength = -2 to 72 by 0.5;
      do PetalWidth= - 5 to 32 by 0.5;
         output;
      end;
   end;
RUN;
%let close = thresholdmin=0 thresholdmax=0 offsetmin=0 offsetmax=0;
%let close = xaxisopts=(&close) yaxisopts=(&close);
PROC TEMPLATE;
   define statgraph contour;
      begingraph;
         layout overlayequated / equatetype=equate &close;
            contourplotparm x=petallength y=petalwidth z=z /
                            contourtype=fill nhint=30;
            scatterplot x=pl y=pw / group=species name='iris'
                        includemissinggroup=false primary=true;
            layout gridded / autoalign=(topleft);
               discretelegend 'iris' / border=false opaque=false;
            endlayout;
         endlayout;
      endgraph;
   end;
RUN;

%macro contden;
   data contour(keep=PetalWidth PetalLength species z pl pw);
      merge plotd(in=d) iris(keep=PetalWidth PetalLength species
                             rename=(PetalWidth=pw PetalLength=pl));
      if d then z = max(setosa,versicolor,virginica);
   run;

   title3 'Plot of Estimated Densities';

   proc sgrender data=contour template=contour;
   run;
%mend;

%macro contprob;
   data posterior(keep=PetalWidth PetalLength species z pl pw _into_);
      merge plotp(in=d) iris(keep=PetalWidth PetalLength species
                             rename=(PetalWidth=pw PetalLength=pl));
      if d then z = max(setosa,versicolor,virginica);
   run;

   title3 'Plot of Posterior Probabilities ';

   proc sgrender data=posterior template=contour;
   run;
%mend;

%macro contclass;
   title3 'Plot of Classification Results';

   proc sgrender data=posterior(drop=z rename=(_into_=z)) template=contour;
   run;
%mend;



/*KOD 9------------------------------------------------------------------------------------*/
/*wyznaczamy liniowe granice klasyfikacji korzystając z------------------------------------*/
/*Normal thoery (method=normal) oraz zakładając stałość macierzy kowariancji (pool=yes)*/
title2 'korzystając z estymacji rozkładu normalnego i stałości wariancji';
PROC DISCRIM data=iris method=normal pool=yes
             testdata=plotdata testout=plotp testoutd=plotd
             short noclassify crosslisterr;
   class Species;
   var Petal:;
RUN;
%contden;
%contprob;
%contclass;



