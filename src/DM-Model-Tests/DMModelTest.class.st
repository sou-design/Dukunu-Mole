Class {
	#name : 'DMModelTest',
	#superclass : 'TestCase',
	#instVars : [
		'model'
	],
	#category : 'DM-Model-Tests',
	#package : 'DM-Model-Tests'
}

{ #category : 'testing' }
DMModelTest class >> isAbstract [
	^ self = DMModelTest
]

{ #category : 'as yet unclassified' }
DMModelTest >> place: anActivityClass on: aPlot for: aTeam [
	^ model place: anActivityClass on: aPlot for: aTeam
]

{ #category : 'as yet unclassified' }
DMModelTest >> plotAt: aRow at: aColumn [
	^ model cellAt: aRow at: aColumn
]

{ #category : 'truncation and round off' }
DMModelTest >> round: aRound [
	model simulationContext currentTimeStep: aRound - 1
]

{ #category : 'running' }
DMModelTest >> setUp [
	super setUp.
	model := DMModel new.
	model init
]

{ #category : 'as yet unclassified' }
DMModelTest >> team: aColor [
	^ model communityOfColor: aColor
]
