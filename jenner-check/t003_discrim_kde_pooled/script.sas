DATA iris;
	set sashelp.iris;
RUN;
/*KOD 2--------------------------------------------------------------------------------*/
/*tworzymy wektor plotdata [-5.0, -4.5, -4.0, ..., 30]---------------------------------*/
/*oraz makra rysujące gęstości i prawdopodobieństwo a posteriori dla każdego z gatunków*/
DATA plotdata;
   do PetalWidth=-5 to 30 by 0.5;
      output;
   end;
RUN;
%MACRO plotden;
   title3 'Plot of Estimated Densities';

   data plotd2;
      set plotd;
      if setosa     < .002 then setosa     = .;
      if versicolor < .002 then versicolor = .;
      if virginica  < .002 then virginica  = .;
      g = 'Setosa    '; Density = setosa;     output;
      g = 'Versicolor'; Density = versicolor; output;
      g = 'Virginica '; Density = virginica;  output;
      label PetalWidth='szerokość płatka w mm';
   run;

   proc sgplot data=plotd2;
      series y=Density x=PetalWidth / group=g;
      discretelegend;
   run;
%MEND;
%MACRO plotprob;
   title3 'Plot of Posterior Probabilities';

   data plotp2;
      set plotp;
      if setosa     < .01 then setosa     = .;
      if versicolor < .01 then versicolor = .;
      if virginica  < .01 then virginica  = .;
      g = 'Setosa    '; Probability = setosa;     output;
      g = 'Versicolor'; Probability = versicolor; output;
      g = 'Virginica '; Probability = virginica;  output;
      label PetalWidth='szerokość płatka w mm';
   run;

   proc sgplot data=plotp2;
      series y=Probability x=PetalWidth / group=g;
      discretelegend;
   run;
%MEND;



/*KOD 5---------------------------------------------------------------------------------*/
/*estymujemy gęstości i prawdopodobieństwo a posteriori każdego gatunku-----------------*/
/*wykorzystując jądrowy estymator gęstości oraz zakładając stałość parametru wygładzenia*/
title2 'Korzystając z KDE ze stałym parametrem wygładzenia';
PROC DISCRIM data=iris method=npar kernel=normal
                r=.4 pool=yes
             testdata=plotdata testout=plotp
                testoutd=plotd
             short noclassify crosslisterr;
   class Species;
   var PetalWidth;
RUN;
%plotden;
%plotprob;



