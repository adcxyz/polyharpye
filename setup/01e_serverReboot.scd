
if (s.serverRunning and: PH.reboot.not) {
	"PH: server already running, not setting config, not rebooting ...\n\n".postln;
} {
	// we are rebooting
	LoadMe("01_serverSetup.scd");
	"*** server uses %.\n".postf(Server.program.basename);

	////// with supernova, we have to set max numOutputBusChannels correctly per interface.
	if (Server.program.basename == "supernova") {
		PH.pos.spks = PH.pos.spks.keep(s.options.numOutputBusChannels);
		PH.numSpks = PH.pos.spks.size;
	};
	"PH.spksName: %, numSpks: %.\n".postf(PH.spksName, PH.numSpks);
	s.reboot({
		"PH: s has quit, rebooting ...".postln;
		fork ({
			while { s.serverRunning.not } { ".".postln; 1.wait }
		}, AppClock);
	}, {
		"\n*** PH: cannot boot! Server.killAll? ".postln;
		'unixCmd("killall scsynth supernova")\n\n'.postln;
	})
};

