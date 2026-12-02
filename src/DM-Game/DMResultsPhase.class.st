Class {
	#name : 'DMResultsPhase',
	#superclass : 'CMGamePhase',
	#category : 'DM-Game-Phases',
	#package : 'DM-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
DMResultsPhase >> name [
	^ 'results'
]

{ #category : 'accessing' }
DMResultsPhase >> resolve [
	game runStep
]
