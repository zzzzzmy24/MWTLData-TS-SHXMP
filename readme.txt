
Data for reviewers of MWTL

The above three files are the data and performance viewing codes 
before and after cancellation in three different scenarios.

The data corrected only for the target frequency band has been added 
to the file. You can see it in "Correct_TS_SHXMP.mat".

Load the data before and after cancellation and obtain performance 
analysis by running the "Spectrum_EVM_BER" in each folder.

The functions in the file can show you the spectrum of the data before 
and after cancellation, EVM, constellation diagram and BER.

The code defaults to viewing the EVM and BER performance of the 
proposed TS_SHXMP. 
If you want to see the performance of the comparison method, you 
can modify the code on line 41:

"RxBB = digFreCon(Correct_TS_SHXMP, fs, -fc_target);"

Just modify the "Correct_TS_SHXMP" to the data you want to view.