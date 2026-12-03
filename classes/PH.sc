/*
PH as project class that keeps all its stuff together,
by putting them inside its dict, q.

PH.dir
PH.defaults
PH.mics.setup

// you can add methods: dict refers to PH.q, then args
PH.boing = { |dict, a, b, c, d|
"boing: ".post; [a, b, c, d].postln;
};

// test
PH.boing(1, 2, 3, 4);

// start PH with:
PH.run

*/

// a flexible project class that redirects everything to internal dict:
PH {  // polyharpye
	classvar <q;
	*initClass {
		q = (
			dir: (),
			// init necessary dicts:
			defaults: (),
			mics: (),
			pos: (),    // all spatial data
			g: (),      // all gui things
			chords: (), // the chords and funcs
			scenes: (), // the switchable scenes
			mtp: (),    // multitouchpad
			mfx: (),    // mainfx

			run: {|self, path|
				path = (path ? self.dir.polyLoadPath);
				path.loadPaths
			},
		);
		q.dir.poly = (PH.filenameSymbol.asString.dirname.dirname +/+ "setup/");

		// prepare defaults
		// load file
		q.dir.polyDefaultsFile = "defaults.scd";
		(q.dir.poly +/+ q.dir.polyDefaultsFile).loadPaths;
		// q inherits defaults
		q.parent = q.defaults;
		// dicts in q inherit from dicts in defaults
		q.keysValuesDo { |key, item|
			var parentItem = q.defaults[key];
			if (item.isKindOf(Dictionary) and: parentItem.isKindOf(Dictionary)) {
				item.parent = q.defaults[key]
			};
		};

		// prepare to load setup with PH.run:
		q.dir.polyLoadFile = "00_loadMe.scd";
		q.dir.polyLoadPath = q.dir.poly +/+ q.dir.polyLoadFile;

	}

	// redirect everything to NTMI.q:
	*doesNotUnderstand { |selector ... args|
		^q.performList(selector, args)
	}
}
