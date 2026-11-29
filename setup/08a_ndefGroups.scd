/******** GENERAL SHOW SETUP

* make groups of all proxies
* stop all sound proxies
* keep all permanent proxies alive
* open all outs to low amp

**** call current setup file!

MFdef(\hideNdefs).(PH.ndef.groups[\Mics]);
MFdef(\showNdefs).(PH.ndef.groups[\Mics]);
*/

NdefPreset.all.do(_.loadSettings);
Ndef.all.localhost.do(_.fadeTime = 1);

PH.ndef = PH.ndef ? ();
PH.ndef.groups = PH.ndef.groups ? ();

PH.ndef.groups[\All] = Ndef.dictFor(s);

// all real, expanded and simulated mic inputs
PH.ndef.groups[\Mics] = [
	Ndef('Pa_micIns'),
	Ndef('Pa_micsAll'),
	Ndef('Pa_micsMax'),
	Ndef('noyzResons'),
	Ndef('noyzMicIns'),
	Ndef('time16'),
];

// all outputs are always playing
PH.ndef.groups[\Outs] = [
	Ndef('Pz_ins2Spk'),
	Ndef('Pz_grid'),
	// Ndef(\Pz_sub),
];

////// ALL THE SOUND THAT CAN PLAY:
PH.ndef.groups[\Sounds] = [
	/// the faves
	Ndef('Ph_sitar1'),
	Ndef('Ph_tabloid'),
	Ndef('Ph_triangul'),
	Ndef('Ph_roRingPaz'),
	Ndef('Ph_glassy'),
	Ndef('Ph_ropeWah'),
	Ndef('Ph_rhythmicon'),
	Ndef('Ph_batucada'),

	// keep them for tryouts
	Ndef('Ph_ropesPure'),
	Ndef('Ph_ropesRingz'),
	Ndef('Ph_ropesClicks'),
	Ndef('Ph_sawAM'),

];

// the top8 we want on 8chan controllers:
PH.ndef.top8 = PH.ndef.groups[\Sounds].keep(8);

// necessary running but non-playing silent ndefs:
PH.ndef.groups[\Perms] = [
	Ndef('Pa_micIns'),
	Ndef('Pa_micsAll'),
	Ndef('Pa_micsMax'),

	Ndef('Pz_ins2Spk'),
	Ndef('time16'),
	Ndef('Pa_time16'),

	Ndef('scale'),
	Ndef('Ph_ropeTrigs'),
	Ndef('Ph_ropePeaks'),
	Ndef('Ph_ropeTrixReals')
];

PH.ndef.groups[\Sounds].do(_.end(0));
try { s.sync };

PH.ndef.groups[\Sounds].do(_.vol_(0.25));

PH.ndef.groups[\Outs].do(_.vol_(0.2));

PH.ndef.unknown = Ndef.all[s.name].as(Array).removeAll([
	PH.ndef.groups[\Mics],
	PH.ndef.groups[\Sounds],
	PH.ndef.groups[\Outs],
	PH.ndef.groups[\Perms],
].flat);

if (PH.ndef.unknown.size > 0) {
	"*** UNKNOWN NDEFS ? \n// PH.ndef.unknown has: ".post;
	PH.ndef.unknown.postln
} {
	"all Ndefs are known in groups.".postln
};

ServerTree.add(MFdef(\wakeUp), s);

MFdef(\wakeUp).add(\perms, {
	"wakeUp perms".postln;
	PH.ndef.groups[\Perms].do { |ndef|
		ndef.stop.resume.wakeUp;
		// wait works, sync does not ???
		0.08.wait;
		// s.sync;
	};
	s.sync;
});

MFdef(\wakeUp).add(\outs, {
	PH.ndef.groups[\Outs].do { |ndef|
		ndef.resume.play;
		0.05.wait;
	};
	s.sync;
});

// other funcs
// leave the oscdef always on, switch only the MFdef
OSCdef(\micTrig).disable;
MFdef(\micTrig).disable(MFdef(\micTrig).activeNames.copy);
MFdef(\micTrig).disable(MFdef(\micTrig).orderedNames);


