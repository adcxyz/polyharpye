"*** loading PH.defaults".postln;
/*
PH can be configured by setting named values before starting:

PH.defaults.mics.setup = [
	(name: \micAir, ins: [0]),
	(name: \micPoly, ins: [1, 2, 3]),
	(name: \micSing, ins: [4, 5, 6, 7, 8, 9])
];

PH.reboot
PH.reboot = true;

PH.server
PH.s

PH.run;
*/

PH.defaults.putAll((
	numSpks: 2,
	numMics: 4,
	numResons: 46,
	randSeed: 666,
	reboot: false,
	// prepare for separate server:
	server: s,
	s: { PH.server }
));

PH.defaults.mics = ();

PH.defaults.mics.setup = [
	(name: \micAir, ins: [0]),
	(name: \micPoly, ins: [1, 2, 3]),
];
