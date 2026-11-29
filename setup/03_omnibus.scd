/*
omnibus plays the omnibus out to the existing speakers.

ServerTree.objects;
Server.program;

---
Ndef('Pa_micIns')  - 6, real microphone inputs ...
Ndef('noyzMicIns') - 6 multitouch inputs ...
Ndef('noyzResons') - 46 multitouch inputs ...

are panned to all the virtual mic inputs:
Ndef(\Pa_micsAll) - the panned virtual mics
-- also has simulated pluck/rub sounds
---


Resonator Ndefs (Sitar, tabloid ...)
PH.ndef.groups[\Sounds]

- have a subset of active channels
- Ndef(\Ph_sitar1).getHalo.myNet
- listen to their subset of channels from Ndef(\Pa_micsAll)
- playN onto PH.pos.omnibus, only their active channels
----

PH.pos.omnibus is the bus all resonators play to
Pz_ins2Spk reads from omnibus and mixes down to PH.numSpks
Pz_grid conditions output with filter and anti-feedback delay


Ndef(\Pz_mainCopy) ?

*/

/*
//OUTPUTS CONNECT TO:
mumuth: 0-28 go to speakers
29 goes to all subs (mono)

*/

// the bus for all the resons
PH.pos.omnibus = PH.pos.omnibus ?? { Bus.audio(s, PH.numResons) }; //rename to power pan??

Spec.add(\hpfreq, [20, 200, \exp]);
Spec.add(\width, [0.2, 20, \exp]);

Spec.add(\driftRate, [0.03, 3, \exp]);
Spec.add(\driftdepth, [0, 1, \amp]);

/////////// Make sure we make Pa_micsAll and Pz_grid
// on adjacent buses, so Spatio can get them together!

// this is for the virtual mics playing into one reson each:
Ndef(\Pa_micsAll).ar(PH.numResons);
// this is for the speakers, conditioned w hipass and mini-delay
Ndef(\Pz_grid).ar(PH.numSpks);

// // ???
// Ndef(\Pz_mainCopy).ar(PH.numSpks);
// Ndef(\Pz_mainCopy, { InFeedback.ar(0, PH.numSpks) });

{
	var nextChanAfterMics = Ndef(\Pa_micsAll).index + Ndef(\Pa_micsAll).numChannels;
	var firstChanOfGrid = Ndef(\Pz_grid).index;
	if (nextChanAfterMics != firstChanOfGrid) {
		"*** SpatioScope will not show correctly".warn;
	} {
		"PH: OK, SpatioScope channels adjacent".postln;
	};
}.value;

////
Ndef(\Pz_grid).parentGroup_(PH.grpList[6]);

Ndef('Pz_ins2Spk').fadeTime = 5;

// mix omnibus, i.e. all reson chans, down to the speakers
Ndef('Pz_ins2Spk', {

	var inBus = PH.pos.omnibus;
	var numIns = inBus.numChannels;
	var numSpkOuts = PH.pos.spks.size;
	var allIns = InFeedback.ar(inBus.index, numIns);

	// works for caeiros and any rings, not generally:
	// pan every reson chan to speaker ring by angle
	if (PH.numSpks > 2) {
		"PH: mixing to ring of %\n".postf(PH.numSpks);
		allIns.sum { |chan, i|
			var angle = PH.pos.mics[i].theta;
			PanAz.ar(PH.numSpks, chan, angle / pi)
		};
	} {
		"PH: mixing to stereo".postln;
		// stereo: just use Pan2 with pos-x to +-1
		allIns.sum { |chan, i|
			var panpos = PH.pos.mics[i].x * 0.125;
			Pan2.ar(chan, panpos)
		};
	};

	// // quick and dirty hack low-cpu hack:
	// // just roll around and add them somewhere
	// var numSums = (numIns / numSpkOuts).roundUp(1);
	// numSpkOuts.collect { |i|
	// 	var sum = 0;
	// 	numSums.do { |j|
	// 		var index = j * numSpkOuts + i;
	// 		if (index < numIns) {
	// 			sum = sum + allIns[index]
	// 		};
	// 	};
	// 	sum;
	// };

	////// custom ones should go here,
	////// e.g. to NTSS: mix to nearest on map

});

try { s.sync };


// very small delaytime drift on outputs shifts acoustic feedback
// common delaytime for all chans keeps panning image,
// individual delaytimes make acoustic feedback more lively
// lowcut for safety only

Ndef('Pz_grid').addSpec(\gain, [0, 4, \amp]);

Ndef('Pz_grid', { |hpfreq = 20, gain = 1.0, limit = 0.5, driftRate = 0.1, driftdepth = 0.1|
	var gridIns = Ndef('Pz_ins2Spk').ar; // PH.numSpks
	var gridOuts = gridIns * ((PH.numSpks.max(8) / PH.numResons).sqrt * gain.lag(1.0));
	var maxDelay = 0.01; // 10 msec
	var commonDelayTime;

	gridOuts = RHPF.ar(gridOuts, hpfreq.lag(1), 0.7);
	// gridOuts = Limiter.ar(gridOuts, limit, 0.005);
	// gridOuts = (gridOuts).tanh;

	//// antifeedback phase shift -
	driftRate = driftRate.lag(1);
	driftdepth = driftdepth.lag(1) * maxDelay * 0.5;


	commonDelayTime = LFDNoise3.kr(driftRate, driftdepth, driftdepth);

	gridOuts = gridOuts.collect { |chan|
		///// share same delaytime to avoid headphone panning drift
		var delaytime = commonDelayTime;
		///// use individual delaytimes in multichan settings?
		// var delaytime = LFDNoise3.kr(driftRate, driftdepth, driftdepth);
		DelayL.ar(chan, maxDelay, delaytime);
	};
});
try { s.sync };

Ndef('Pz_grid').set('hpfreq', 20, 'amp', 1.0);
Ndef('Pz_grid').play(vol: 0.5);

try { s.sync };

///////////
// // mono sub Ndef on SC chan 29 == hardware out 30
// Ndef(\Pz_sub).parentGroup_(PH.grpList[6]);
// Spec.add(\hicut, [80, 150]);
// Spec.add(\locut, [20, 40]);
//
// // play out to chans
// Ndef(\Pz_sub, {|locut =25, hicut = 120, amp = 1.0, limit = 0.99|
// 	var ins = InFeedback.ar(PH.pos.omnibus.index, PH.pos.omnibus.numChannels).sum;
// 	var subsnd = RLPF.ar(ins, hicut.lag(1), 0.7);
// 	subsnd = RHPF.ar(subsnd, locut.lag(1), 0.7) * (amp * (PH.numResons ** -0.5));
// 	// PeakFollower.ar(subsnd).poll;
// 	Limiter.ar(subsnd, limit);
// }).play(7, vol: 0);
//
// fork { 0.5.wait; Ndef(\Pz_sub).end };

// // instead of a subBus, play onto subs directly with:
// Ndef(\Pz_sub).bus;
// //
