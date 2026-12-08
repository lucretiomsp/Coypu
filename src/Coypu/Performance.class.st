"
A performance is a Dictionary subclass used for live coding package.


"
Class {
	#name : 'Performance',
	#superclass : 'Dictionary',
	#instVars : [
		'performer',
		'freq',
		'backup',
		'bpm',
		'transportStep',
		'activeProcess',
		'dirtMIDIDevice',
		'activeDSP',
		'stepAdvancement',
		'maxStepNumber',
		'logger',
		'activePhuckVM'
	],
	#classInstVars : [
		'uniqueInstance',
		'orbit',
		'performanceType',
		'scale'
	],
	#category : 'Coypu-Performance',
	#package : 'Coypu',
	#tag : 'Performance'
}

{ #category : 'assignments' }
Performance class >> forDsp: aDsp [

| instance |

instance := self  uniqueInstance .
instance performer: PerformerPhausto new.
instance activeDSP: aDsp.

^ instance
]

{ #category : 'assignments' }
Performance class >> forLocal [

^  self uniqueInstance performer: PerformerLocal new.


]

{ #category : 'assignments' }
Performance class >> forMIDI [

	^ self uniqueInstance performer: PerformerMIDI new
]

{ #category : 'assignments' }
Performance class >> forMIDIDevice: aMIDIDevice [

| mout  |
mout := MIDISender new.


mout  openWithDevice: aMIDIDevice .

^ self uniqueInstance  performer: PerformerMIDI new.



]

{ #category : 'assignments' }
Performance class >> forPhuck: aPhuckVM [


	| instance |
	instance :=  uniqueInstance performer:  PerformerPhuck new;
		activePhuckVM: aPhuckVM.
	^ instance
]

{ #category : 'system startup' }
Performance class >> forgetInvalidDSPs [
	"Run by Phausto at image start-up (DSP class >> #startUp:)"

	<phaustoStartUp>
	uniqueInstance ifNotNil: [ :performance | performance forgetInvalidActiveDSP ]
]

{ #category : 'instance creation' }
Performance class >> new [ 

^ Error new signal: 'Performance is a singleton -- Use unique instance instead'
]

{ #category : 'accessing' }
Performance class >> orbit [

	^ orbit
]

{ #category : 'accessing' }
Performance class >> orbit: anInteger [

	orbit := anInteger % 12
]

{ #category : 'accessing' }
Performance class >> performanceType [

	^ performanceType
]

{ #category : 'accessing' }
Performance class >> performanceType: aPerformanceType [

	performanceType := aPerformanceType 
]

{ #category : 'initialization' }
Performance class >> reset [

	<script>
	uniqueInstance := nil
]

{ #category : 'accessing' }
Performance class >> scale [
	"The scale used by fillWithRandomNotesFromScale and fillWithRandomMelody. Chromatic from middle C until you set one: Performance scale: (Scale minor: 62)"

	^ scale ifNil: [ scale := Scale chromatic: 60 ]
]

{ #category : 'accessing' }
Performance class >> scale: aScale [
	"Set the scale before starting, for example: Performance scale: (Scale minor: 62)"

	scale := aScale
]

{ #category : 'instance creation' }
Performance class >> uniqueInstance [

	<onTheFlyEssentials>
	^ uniqueInstance ifNil: [
			  self orbit: 0.
			  uniqueInstance := super new
				                    performanceType: PerfType new;
				                    maxStepNumber: SmallInteger maxVal;
				                    logger: MyoLogger new;
				                    yourself ]
		
]

{ #category : 'accessing' }
Performance >> activeDSP [
	^ activeDSP 
]

{ #category : 'accessing' }
Performance >> activeDSP: aDSP [
	activeDSP := aDSP
]

{ #category : 'accessing' }
Performance >> activePhuckVM [
	^ activePhuckVM
]

{ #category : 'accessing' }
Performance >> activePhuckVM: aPhuckVM [
	activePhuckVM := aPhuckVM
]

{ #category : 'accessing' }
Performance >> activeProcess [

	^ activeProcess
]

{ #category : 'accessing' }
Performance >> activeProcess: anObject [

	activeProcess := anObject
]

{ #category : 'performance  - adding' }
Performance >> add: aSequencer channel: anIntegerBetween1And16 [

	aSequencer midiChannel: anIntegerBetween1And16. 
	super add: aSequencer.
]

{ #category : 'accessing' }
Performance >> at: key put: anObject [
	"Set the value at key to be anObject.  If key is not found, create a
	new entry for key and set is value to anObject. Answer anObject."

	super at: key put: anObject.
	
	"implement later tracks visualizers"
	"self trackVisualizers
		at: key
		put: (MfPatternElement new display: anObject gates).
		self perfVisualizer root addChild: (trackVisualizers at: key)."
]

{ #category : 'LiveCoding - Performance' }
Performance >> backup [

	
	^ backup
]

{ #category : 'accessing' }
Performance >> backup: anObject [

	backup := anObject
]

{ #category : 'accessing' }
Performance >> bpm [

	^ bpm
]

{ #category : 'accessing' }
Performance >> bpm: aBpm [
	freq := 60 / 4 / aBpm.
	"also send an OSC message if anybody listening"
	aBpm toLocal: 'performanceBPM'
	


]

{ #category : 'accessing' }
Performance >> dirtMIDIDevice [

	^ dirtMIDIDevice
]

{ #category : 'accessing' }
Performance >> dirtMIDIDevice: aString [
	"select a SuperDirt MIDI device for the Performance"
	dirtMIDIDevice := aString
]

{ #category : 'assignments' }
Performance >> forDsp: aDsp [

| p |

p := self class uniqueInstance .
p performer: PerformerPhausto new.
p activeDSP: aDsp.

^ p
]

{ #category : 'assignments' }
Performance >> forLocal [

| p |

p := self class uniqueInstance .
p performer: PerformerLocal new.

^ p
]

{ #category : 'assignments' }
Performance >> forMIDI [

	| p |
p := Performance uniqueInstance .
p performer: PerformerMIDI new.
	^ p
]

{ #category : 'assignments' }
Performance >> forPhuck: aPhuckVM [
	self
		performer: PerformerPhuck new;
		activePhuckVM: aPhuckVM.
	^ self
]

{ #category : 'system startup' }
Performance >> forgetInvalidActiveDSP [
	"After an image restart the active DSP has no native object any more (null handle): drop it.
	 Coypu does not depend on Phausto, hence #isNull instead of naming DSP"

	((activeDSP respondsTo: #isNull) and: [ activeDSP isNull ]) ifTrue: [ activeDSP := nil ]
]

{ #category : 'accessing' }
Performance >> freq [
	
	^ freq 
]

{ #category : 'accessing' }
Performance >> freq: aDurationInSeconds [
	"use for playback speed"
<onTheFlyEssentials>
	freq := aDurationInSeconds
	"	self performer freq: aDurationInSeconds "
]

{ #category : 'LiveCoding - Performance' }
Performance >> incrementTransportStep [

	transportStep := (transportStep + 1) rem: self maxStepNumber
]

{ #category : 'initialization' }
Performance >> initialize: aSize [

	super initialize: aSize.
	activeProcess := Process new terminate.
	freq := 132 bpm.
	self muteAll
]

{ #category : 'testing' }
Performance >> isPerformance [

	^ true
]

{ #category : 'accessing' }
Performance >> length [
	"return the number of steps of the largest array contained in the performance values"

	| valuesSizes maxLength |
	valuesSizes := (1 to: self values size) collect: [ :i |
		               ((self values at: i) at: 1) size ].
	maxLength := valuesSizes inject: 0 into: [ :a :c | a max: c ].
	^ maxLength
]

{ #category : 'accessing' }
Performance >> logger [ 

^ logger
]

{ #category : 'accessing' }
Performance >> logger: aMyoLogger [

logger := aMyoLogger 
]

{ #category : 'LiveCoding - Performance' }
Performance >> loop: anInteger [

self maxStepNumber: anInteger
]

{ #category : 'accessing' }
Performance >> maxStepNumber [ 
^ maxStepNumber
]

{ #category : 'accessing' }
Performance >> maxStepNumber: anInteger [

maxStepNumber := anInteger 
]

{ #category : 'muting and soloing' }
Performance >> mute: aKeyOrAnArrayOfKeys [
	"remove all the keys in the arrayOfKeys from the Performance or remove just a single key"

	<onTheFlyEssentials>
	self temporarySave.
	aKeyOrAnArrayOfKeys isArray
		ifTrue: [
		aKeyOrAnArrayOfKeys do: [ :i | self removeKey: i ifAbsent: [ ] ] ]
		ifFalse: [
				self  removeKey: aKeyOrAnArrayOfKeys ifAbsent: [ ].
				self performanceType class = PerfTypeMooflod ifTrue: [
						self performanceType visualizer cleanRow:
							(self performanceType visualizer tracks at: aKeyOrAnArrayOfKeys).
						self performanceType visualizer tracks removeKey:
							aKeyOrAnArrayOfKeys ] ]
]

{ #category : 'muting and soloing' }
Performance >> muteAll [
	" remove all keys from the Performance"

	self temporarySave.
	self keys do: [ :i | self removeKey: i ifAbsent: [ nil ] ]
]

{ #category : 'LiveCoding - satelliteEvent' }
Performance >> pacaDance [

	"convenience method created for the ICLC2023 performance - it just play the performance at 132 bpm for 4096 bars"

	| aRateInSeconds aNumberOfSteps step beatInSeconds gateTime |
	aRateInSeconds := 132 bpm.
	aNumberOfSteps := 4096 bars.
	'x' asPacaAddress. "if PacaAddress is not stored yet"
	self resetAllSequencers. "reset all the sequencers"
	"as in early hardware sequencers, default gatetime is 80% of the step duration"

	bpm := 60 / (aRateInSeconds * 4).

	gateTime := aRateInSeconds * 0.8.
	beatInSeconds := aRateInSeconds * 4.
	step := 0.


	^ [ 
	  bpm toKyma: 'BPM'.


	  aNumberOfSteps timesRepeat: [ 
		  (Delay forSeconds: aRateInSeconds) wait.
		  " test if dictionary values is an Array of two arrays or as defined, a sequence"

		  self keysAndValuesDo: [ :key :value | 
			  value isSequencer
				  ifTrue: [ 
					  (value gates at: (step modulo: value gatesSize)) = 1
						  ifTrue: [ 
							  | note |
							  note := value notes at:
								          (value noteIndex modulo: value notesSize).
							  key asString
								  toKymaAsGate: gateTime
									  *
									  (value durations at:
										   (value noteIndex modulo: value durationsSize))
								  note: note.

							  "maybe this part is not useful anymore"
							  value durations isArray
								  ifTrue: [ 
									  (value durations at:
										   (value noteIndex modulo: value durationsSize)) toKyma:
										  key asString , 'Duration' ].

							  "experimental, for extra control parameter"
							  value extra1 notNil
								  ifTrue: [ 
									  ((value extra1 at: 2) at:
										   (value noteIndex modulo: value extra1Size)) toKyma:
										  key asString , (value extra1 at: 1) ].

							  "new experimental, for second extra control"
							  value extra2 notNil
								  ifTrue: [ 
									  ((value extra2 at: 2) at:
										   (value noteIndex modulo: value extra2Size)) toKyma:
										  key asString , (value extra2 at: 1) ].


							  value noteIndex: value noteIndex + 1

							  "noteIndex := noteIndex + 1." ]
						  ifFalse: [ nil ] ]
				  ifFalse: [ 
				  (value at: (step modulo: value size)) toKyma: key asString ] ].

		  "step is incrementing in any case"
		  step := step + 1 ] ] forkAt: Processor timingPriority
]

{ #category : 'accessing' }
Performance >> performanceType [
	^ self class performanceType
]

{ #category : 'accessing' }
Performance >> performanceType: aPerformanceType [ 
	^ self class performanceType: aPerformanceType 
]

{ #category : 'accessing' }
Performance >> performer [

	^ performer
]

{ #category : 'accessing' }
Performance >> performer: aPerformer [
	"choose a Performer for the Performance"

	" to be safe, it clear the performance"

	Performance uniqueInstance muteAll.
	performer := aPerformer.
	Performance uniqueInstance muteAll.
	
]

{ #category : 'playing' }
Performance >> play [
	" reset all the Sequencers"
	self resetAllSequencers.

	"just on performance at once"
	self activeProcess  
		ifNil:  [ self performer play ] 
		ifNotNil: [ (self activeProcess isTerminated )
							 ifTrue: [ self performer play ] ]
.


	
]

{ #category : 'playing' }
Performance >> playCyclicFor: aNumberOfSteps [
	"what happens depends on the Performance type! "

	<onTheFlyEssentials>
	self class performanceType playCyclicFor: aNumberOfSteps.
	"self class performanceType asString traceCr"
	self logger stream << 'UZU PERFORMANCE STARTED WITH: '
	<< self class performanceType asString
]

{ #category : 'playing' }
Performance >> playFor: aNumberOfSteps [
	"what happens depends on the Performance type! "

	<onTheFlyEssentials>
	self class performanceType playFor: aNumberOfSteps.
	"self class performanceType asString traceCr"
	self logger stream << 'PERFORMANCE STARTED WITH: ' << (self class performanceType asString)
]

{ #category : 'playing' }
Performance >> playKymaSequencFor: aNumberOfSteps [

"with this method you can chane the Performance speed in real time! "
	" iterate over a process for self times, at a rate of aRateInMilliSeconds for step, through a dictionary of patterns, containing arrays of numbers as values and symbols represnting the OSC address without slash that will be sent out.
an OSC with the address /vcs/BPM/1 with the rate converted in BeatsPerMinutes"

	| step beatInSeconds gateTime |
	'x' asPacaAddress. "if PacaAddress is not stored yet"
	self resetAllSequencers. "reset all the sequencers"
	"as in early hardware sequencers, default gatetime is 80% of the step duration"


	step := 0.


	^ [ 
	  bpm := 60 / (self freq * 4).

	  gateTime := self freq * 0.8.
	  beatInSeconds := self freq * 4.
	  bpm toKyma: 'BPM'.


	  aNumberOfSteps timesRepeat: [ 
		  (Delay forSeconds: self freq) wait.
		  " test if dictionary values is an Array of two arrays or as defined, a sequence"

		  self keysAndValuesDo: [ :key :value | 
			  value isSequencer
				  ifTrue: [ 
					  (value gates at: (step modulo: value gatesSize)) = 1
						  ifTrue: [ 
							  | note |
							  note := value notes at:
								          (value noteIndex modulo: value notesSize).
							  key asString
								  toKymaAsGate: gateTime
									  *
									  (value durations at:
										   (value noteIndex modulo: value durationsSize))
								  note: note.

							  "maybe this part is not useful anymore"
							  value durations isArray
								  ifTrue: [ 
									  (value durations at:
										   (value noteIndex modulo: value durationsSize)) toKyma:
										  key asString , 'Duration' ]
								  ifFalse: [ nil ].

							  "experimental, for extra control parameter"
							  value extra1 notNil
								  ifTrue: [ 
									  ((value extra1 at: 2) at:
										   (value noteIndex modulo: value extra1Size)) toKyma:
										  key asString , (value extra1 at: 1) ]
								  ifFalse: [ nil ].

							  "new experimental, for second extra control"
							  value extra2 notNil
								  ifTrue: [ 
									  ((value extra2 at: 2) at:
										   (value noteIndex modulo: value extra2Size)) toKyma:
										  key asString , (value extra2 at: 1) ]
								  ifFalse: [ nil ].


							  value noteIndex: value noteIndex + 1

							  "noteIndex := noteIndex + 1." ]
						  ifFalse: [ nil ] ]
				  ifFalse: [ 
				  (value at: (step modulo: value size)) toKyma: key asString ] ].

		  "step is incrementing in any case"
		  step := step + 1 ] ] forkAt: Processor timingPriority
]

{ #category : 'playing' }
Performance >> playKymaSequenceAt: aRateInSeconds for: aNumberOfSteps [

	" iterate over a process for self times, at a rate of aRateInMilliSeconds for step, through a dictionary of patterns, containing arrays of numbers as values and symbols represnting the OSC address without slash that will be sent out.
an OSC with the address /vcs/BPM/1 with the rate converted in BeatsPerMinutes"

	| step beatInSeconds gateTime |
	'x' asPacaAddress. "if PacaAddress is not stored yet"
	self resetAllSequencers. "reset all the sequencers"
	"as in early hardware sequencers, default gatetime is 80% of the step duration"

	bpm := 60 / (aRateInSeconds * 4).

	gateTime := aRateInSeconds * 0.8.
	beatInSeconds := aRateInSeconds * 4.
	step := 0.


	^ [ 
	 
	  bpm toKyma: 'BPM'.


	  aNumberOfSteps timesRepeat: [ 
		  (Delay forSeconds: aRateInSeconds) wait.
		  " test if dictionary values is an Array of two arrays or as defined, a sequence"

		  self keysAndValuesDo: [ :key :value | 
			  value isSequencer
				  ifTrue: [ 
					  (value gates at: (step modulo: value gatesSize)) = 1
						  ifTrue: [ 
							  | note |
							  note := value notes at:
								          (value noteIndex modulo: value notesSize).
							  key asString
								  toKymaAsGate: gateTime
									  *
									  (value durations at:
										   (value noteIndex modulo: value durationsSize))
								  note: note.

							  "maybe this part is not useful anymore"
							  value durations isArray
								  ifTrue: [ 
									  (value durations at:
										   (value noteIndex modulo: value durationsSize)) toKyma:
										  key asString , 'Duration' ]
								  ifFalse: [ nil ].

							  "experimental, for extra control parameter"
							  value extra1 notNil
								  ifTrue: [ 
									  ((value extra1 at: 2) at:
										   (value noteIndex modulo: value extra1Size)) toKyma:
										  key asString , (value extra1 at: 1) ]
								  ifFalse: [ nil ].

							  "new experimental, for second extra control"
							  value extra2 notNil
								  ifTrue: [ 
									  ((value extra2 at: 2) at:
										   (value noteIndex modulo: value extra2Size)) toKyma:
										  key asString , (value extra2 at: 1) ]
								  ifFalse: [ nil ].


							  value noteIndex: value noteIndex + 1

							  "noteIndex := noteIndex + 1." ]
						  ifFalse: [ nil ] ]
				  ifFalse: [ 
				  (value at: (step modulo: value size)) toKyma: key asString ] ].

		  "step is incrementing in any case"
		  step := step + 1 ] ] forkAt: Processor timingPriority
]

{ #category : 'removing' }
Performance >> remove: aKey [
	"shorter version of removeKey:"

	self removeKey: aKey ifAbsent: [  ] 
]

{ #category : 'initialization' }
Performance >> resetAllSequencers [
	"reset noteIndex fro all the sequencers in the Performance. "

	self keysAndValuesDo: [ :key :value |
		value isSequencer
			ifTrue: [ value noteIndex: 1 ] ]
]

{ #category : 'LiveCoding - Performance' }
Performance >> restore [
	"put back the tracks and the tempo saved by temporarySave, mute:, muteAll or solo:"

	backup ifNil: [ ^ self ].
	backup keysAndValuesDo: [ :k :v | self at: k put: v ].
	self keysAndValuesRemove: [ :k :v | (backup includesKey: k) not ].
	self bpm: 60 / 4 / backup freq
]

{ #category : 'modifying' }
Performance >> rhythm: aRhythmOrSeq [
	"Set every sequencer's gates to the gates of the given rhythm or sequencer,
	 keeping each track's key and other state."
	| theGates |
	theGates := aRhythmOrSeq asRhythm gates.
	self valuesDo: [ :seq | seq gates: theGates copy ].
	^ self
]

{ #category : 'accessing' }
Performance >> scale [
	"The scale of the performance, kept on the class side so it can be set before the performance starts"

	^ self class scale
]

{ #category : 'accessing' }
Performance >> scale: aScale [
	"p scale: (Scale minor: 62) is the same as Performance scale: (Scale minor: 62)"

	self class scale: aScale
]

{ #category : 'muting and soloing' }
Performance >> solo: aKeyOrAnArrayOfKeys [

<onTheFlyEssentials>
	| anArrayOfKeys "tracks" |
	self temporarySave.
	anArrayOfKeys := self keys.
	aKeyOrAnArrayOfKeys isArray
		ifTrue: [
			self keysAndValuesRemove: [ :keys :values |
				(aKeyOrAnArrayOfKeys includes: keys) not ] ]
		ifFalse: [
			self keysAndValuesRemove: [ :keys :values |
				keys ~= aKeyOrAnArrayOfKeys ] ].
	self performanceType class = PerfTypeMooflod ifFalse: [ ^ self ].

	self performanceType visualizer tracks keysAndValuesDo: [ :k :v |
		k ~= aKeyOrAnArrayOfKeys ifTrue: [
			self performanceType visualizer cleanRow: v ] ].
	"self performanceType visualizer tracks removeKey: aKeyOrAnArrayOfKeys"
	self performanceType visualizer tracks:
		(self performanceType visualizer tracks keysAndValuesRemove: [ :k :v |
			 k ~= aKeyOrAnArrayOfKeys ])
]

{ #category : 'accessing' }
Performance >> stepAdvancement [

	^ stepAdvancement
]

{ #category : 'accessing' }
Performance >> stepAdvancement: aProcess [

	stepAdvancement := aProcess
]

{ #category : 'accessing' }
Performance >> stop [

	self performanceType stop.
]

{ #category : 'modifying' }
Performance >> swap: firstKey with: secondKey [
"swap the values of two perfromance keys"
	| tempValue |
	tempValue := self at: firstKey.
	self at: firstKey put: (self at: secondKey).
	self at: secondKey put: tempValue
]

{ #category : 'modifying' }
Performance >> temporarySave [

"a copy keeps the tracks (with fresh associations) and settings like freq"

	backup := self copy.
	backup backup: nil
]

{ #category : 'accessing' }
Performance >> transportStep [
	^ transportStep
]

{ #category : 'accessing' }
Performance >> transportStep: anInteger [
	transportStep := anInteger 
]

{ #category : 'modifying' }
Performance >> transpose: anInteger [ 
	self valuesDo: [ :v | v transpose: anInteger ]
]

{ #category : 'accessing' }
Performance >> type [
	^ self class type
]

{ #category : 'accessing' }
Performance >> type: aPerformanceType [ 
	^ self class type: aPerformanceType 
]

{ #category : 'LiveCoding - Performance' }
Performance >> unloop [ 

self maxStepNumber: SmallInteger maxVal 
]

{ #category : 'as yet unclassified' }
Performance >> unloop: anInteger [ 
	self unloop .
]

{ #category : 'LiveCoding - Performance' }
Performance >> unmute: aKeyInPerformance [
	"convenience method to unsolo a key in the performance"
	
	self restore
]

{ #category : 'LiveCoding - Performance' }
Performance >> unsolo: aKeyInPerformance [
	"convenience method to unsolo a key in the performance"
	
	self restore
]
