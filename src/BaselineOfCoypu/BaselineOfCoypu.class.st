Class {
	#name : 'BaselineOfCoypu',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfCoypu',
	#package : 'BaselineOfCoypu'
}

{ #category : 'baselines' }
BaselineOfCoypu >> baseline: spec [

	<baseline>
	spec for: #common do: [ "External dependencies"
			spec
				package: 'OSC'
				with: [ spec repository: 'github://Ducasse/OSC/src' ];
				baseline: 'Phausto'
				with: [ spec repository: 'github://lucretiomsp/phausto:main/src' ].

			"Project packages"
			spec
				package: 'Coypu' with: [ spec requires: #( 'OSC' 'Phausto' ) ];
				package: 'Coypu-Tests' with: [ spec requires: #( 'Coypu' ) ].

			spec group: 'default' with: #( 'Coypu' 'Coypu-Tests' ) ]
]
