libname hw3 "/home/u64140125/803/Hw/HW3";
run;

proc iml;
/*reading in variable names into a matrix*/
varnames = {"NACCZMMS" "NACCZLMI" "NACCZLMD" "NACCZDFT" "NACCAGEB"};
use hw3.exercise4;
read all var varnames into CG; /*naming the matrix*/
close hw3.exercise4;

   /* replacing missing codes (-99, 99) for all columns except NACCAGEB */
do j = 1 to ncol(CG)-1;
idx = loc(CG[,j]= 99 | CG[,j]= -99); /*locates if value is -99 OR 99*/
if ncol(idx)>0 then CG[idx,j]=.; /*If any of hese values are found then replace with missing*/
end;

/*Calculating mean of variables*/
   n = nrow(CG);
   Cognition = j(n,1,.);     

   do i = 1 to n;
      row = CG[i,1:4];                /* grab the 4 scores */
      nonmiss = loc(row^=.);          /* indices of nonmissing values */
      if ncol(nonmiss) > 0 then
         Cognition[i] = mean(row[nonmiss]);  /* mean of nonmissing */
   end;
k = CG || Cognition; /*naming a new matrix with appended cognition*/
cnames = varnames || {"Cognition"}; /*appending into the column names*/
print (k[1:30,])[label="Mean Cognition" c=cnames]; 

/*Identifying subjects with mean cognitive score <-1.5*/
low_score=loc(k[,6] ^= . & k[,6]<-1.5);
if ncol(low_score) > 0 then do;
   print (low_score`)[label="Subject"];
end;
else do;
   print "No subjects have Cognition < -1.5";
end;

/*Creating IMPAIRED dataset*/
create IMPAIRED from low_score;
append from low_score;
close IMPAIRED;

/*running proc REG with model cognition=age*/
/*Creating dataset from matrix k*/
create ds1 from k[colname=cnames];
append from k;
close ds1;

/*calling procedure*/
submit;
proc reg data=ds1;
model cognition=NACCAGEB;
run;
endsubmit;
quit;


