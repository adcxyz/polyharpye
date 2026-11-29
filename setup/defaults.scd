"*** loading PH.defaults".postln;
/*
PH can be configured by setting named values before starting:

PH.numInsMic = 6;
PH.numInsHex = 3;
PH.numInsAir = 1;

PH.numMics = 10;
PH.numResons = 65;

PH.run;

*/

PH.defaults.putAll((
	numSpks: 2,
	numMics: 4,
	numResons: 46,
	randSeed: 666
));
