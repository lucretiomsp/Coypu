Class {
	#name : 'PerformanceTest',
	#superclass : 'TestCase',
	#instVars : [
		'perf'
	],
	#category : 'Coypu-Tests',
	#package : 'Coypu',
	#tag : 'Tests'
}

{ #category : 'running' }
PerformanceTest >> setUp [
	super setUp.

	perf := Performance uniqueInstance performer: PerformerLocal new.
	perf freq: 220 bpm.
]

{ #category : 'tests' }
PerformanceTest >> testChangeIndexOfSeq [

| p |
p := Performance uniqueInstance .
16 downbeats to: #kick.
#kick index: '1 2 3'.
self assert: (((p at: #kick ) extraParams ) at: #Index) equals: #(1 2 3). 
]

{ #category : 'tests' }
PerformanceTest >> testChangeNotesOfSeq [

	| p |
	p := Performance uniqueInstance.
	4 downbeats to: #kick.
	#kick rhythm: 4 upbeats.
	self assert: (p at: #kick) gates   equals: #( 0 0 1 0 ) asRhythm 
]

{ #category : 'tests' }
PerformanceTest >> testForgetInvalidActiveDSP [
	"A stand-in Performance, never the real one; a null ExternalAddress plays the invalid DSP"

	| performance |
	performance := Performance basicNew.
	performance activeDSP: ExternalAddress new.
	performance forgetInvalidActiveDSP.
	self assert: performance activeDSP isNil.
	performance activeDSP: #live.
	performance forgetInvalidActiveDSP.
	self assert: performance activeDSP equals: #live
]

{ #category : 'tests' }
PerformanceTest >> testSetBpm [

perf bpm: 240.
self assert: perf freq equals: 1/16.
]

{ #category : 'tests' }
PerformanceTest >> testTranspose [

	| p |
	p := Performance uniqueInstance.
	#downbeats to: #kick.
	#upbeats to: #snare.
	p transpose: 3.
	self assert: (p at: #kick) notes equals: #( 63 63 63 63 ).
	self assert: (p at: #snare) notes equals: #( 63 63 63 63 )
]
