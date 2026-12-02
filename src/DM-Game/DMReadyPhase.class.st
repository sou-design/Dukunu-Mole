Class {
	#name : 'DMReadyPhase',
	#superclass : 'CMGamePhase',
	#category : 'DM-Game-Phases',
	#package : 'DM-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
DMReadyPhase >> name [
	^ 'ready'
]

{ #category : 'accessing' }
DMReadyPhase >> resolve [
	game startRound
]
