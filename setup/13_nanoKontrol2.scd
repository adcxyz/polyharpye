/////// nanoKontrol!

MKtlGUI.showLabels = true;
MKtl.find(\midi);
MKtl(\nanoPH, PH.nanoID ? "*trol2");
/*
MKtl(\nanoPH).gui;
*/
///// scenes are:
// S 1 2 3 4,
// M 1 2 3 4,
// S 5 6 7 8,
// M 5 6 7 8,

Butz(\poly).add(\nanoPH, { WinBounds.showOrMake(\nanoPH) });
WinBounds.addMake(\nanoPH, { MKtl(\nanoPH).gui.showLabels.parent });


MKtl(\nanoPH).elAt(\bt, [\S, \M]).flat.do { |el, sceneIndex|
	el.elemDesc.label = PH.scenes.all[sceneIndex].name;
	el.action = { |el|
		if (el.isOn) {
			defer {
				PH.scenes.buts[sceneIndex].valueAction_(1);
			};
		};
	};
};

// transport buttons switch scales
MKtl(\nanoPH).elAt(\tr).flat.keep(4).do { |el, scaleIndex|
	var scaleNames = [ \scaleGM, \scaleGMRev, \scaleHung23, \scaleHung42];
	el.elemDesc.label = scaleNames[scaleIndex].asString.drop(5);
	el.action = { |el|
		if (el.isOn) {
			defer {
				Butz(\poly).run(scaleNames[scaleIndex].postcs);
			};
		};
	};
};


// hard volume:
PH.volSpec = [-90, 6, \db].asSpec;
MKtl('nanoPH').elAt(\kn, 7).elemDesc.label = "s.vol";
MKtl('nanoPH').elAt(\kn, 7).action = { |kn|
	var voldB = PH.volSpec.map(kn.value).round(0.01);
	"mainVol: % dB\n".postf(voldB);
	s.volume = voldB;
};

// // ----- this works only if used with NTMI-like MainFX:
// // leave last knob at direct volume control for emergency OFF
// MKtl(\nanoPH).elAt(\kn, 7).elemDesc.label = "VOL";
// MKtl(\nanoPH).elAt(\kn, 7).action = { |el|
// 	el.elemDesc.label = "VOL";
// 	MainFX(s).set(\mainVol, (el.value * 2).squared)
// };

MKtl(\nanoPH).elAt(\tr, \tleft).action = { |bt|
	if (bt.isOn.not) {
		MFdef(\mainPreStep).(1);
	};
};
MKtl(\nanoPH).elAt(\tr, \tright).action = { |bt|
	if (bt.isOn.not) {
		MFdef(\mainPreStep).(-1);
	}
};

// three buttons to read for number of nets to activate
MKtl(\nanoPH).elAt(\tr, \mset).elemDesc.label = "RDN1";
MKtl(\nanoPH).elAt(\tr, \mleft).elemDesc.label = "RDN2";
MKtl(\nanoPH).elAt(\tr, \mright).elemDesc.label = "RDN4";

MKtl(\nanoPH).elAt(\tr, \cycle).elemDesc.label = "swap";
MKtl(\nanoPH).elAt(\tr, \cycle).action = { |bt|
	var numPairs2Swap = 3;
	// if mset, mright or mleft buttons are down, reset nodes in 3 sizes:
	case { bt.source.elAt(\tr, \mright).isOn } {
		"swap ALL".postln;
		numPairs2Swap = 24;
	} { bt.source.elAt(\tr, \mleft).isOn } {
		"swap 1/2".postln;
		numPairs2Swap = 12;
	} { bt.source.elAt(\tr, \mset).isOn } {
		"swap 1/4".postln;
		numPairs2Swap = 6;
	} {
		"swap 1/8".postln;
	};
	PH.modScale(numPairs2Swap);
};


// top 8 sounds to toggle directly:
PH.ndef.groups.top8.do { |ndf, i|
	var ndefname = ndf.key.asString.drop(3).keep(4);
	// slider softsets vol and pauses when 0
	MKtl(\nanoPH).elAt(\sl, i).elemDesc.label = ndefname ++ " vol";
	MKtl(\nanoPH).elAt(\sl, i).action = { |sl|
		ndf.softVol_(sl.value, lastVal: sl.prevValue);
	};
	// button R toggles on/off
	// ? hold down modifier to get full chans?

	MKtl(\nanoPH).elAt(\bt, \R, i).elemDesc.label = ndefname ++ " play";
	MKtl(\nanoPH).elAt(\bt, \R, i).action = { |bt|
		var numNodes;
		if (bt.isOn) {
			if (ndf.monitor.isPlaying) {
				ndf.stop
			} {
				// if mset, mright or mleft buttons are down, reset nodes in 3 sizes:
				case { bt.source.elAt(\tr, \mright).isOn } {
					"many nodes".postln;
					numNodes = 4;
				} { bt.source.elAt(\tr, \mleft).isOn } {
					"half nodes".postln;
					numNodes = 2;
				} { bt.source.elAt(\tr, \mset).isOn } {
					"few nodes".postln;
					numNodes = 1;
				} {
					"keep nodes".postln;
				};
				if (numNodes.isNil) {
					// just play with previous nodes
					ndf.play;
				} {
					MFdef(\playRandGroups).value(ndf, numNodes);
				};
			}
		}
	}
};
//

// set input volumes for sources: MTP
PH.mtpAmp = 1;
MKtl('nanoPH').elAt(\kn, 5).elemDesc.label = "mtpAmp";
MKtl('nanoPH').elAt(\kn, 5).action = { |kn|
	PH.mtpAmp = (kn.value * 2).round(0.0001);
	"PH.mtpAmp: %\n".postf(PH.mtpAmp);
};

// mics2 polyResons
MKtl('nanoPH').elAt(\kn, 6).elemDesc.label = "mics2Pol";
MKtl('nanoPH').elAt(\kn, 6).action = { |kn|
	"mics2Poly: %\n".postf(kn.value.squared.ampdb.round(0.1));
	Ndef('Pa_micIns').setUni(\gain, kn.value);
};


MKtl('nanoPH').elAt(\sl, 7).elemDesc.label = "poly Vol";
MKtl('nanoPH').elAt(\sl, 7).action = { |el|
	"poly Vol: ".post;
	Ndef(\Pz_ins2Spk).vol_(el.value.squared.postln);
};

