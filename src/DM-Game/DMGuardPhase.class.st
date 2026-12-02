Class {
	#name : 'DMGuardPhase',
	#superclass : 'CMGamePhase',
	#category : 'DM-Game-Phases',
	#package : 'DM-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
DMGuardPhase >> accepts: aValue from: aPlayer [
	^ aValue includesKey: 'guard'
]

{ #category : 'accessing' }
DMGuardPhase >> name [
	^ 'guard'
]

{ #category : 'accessing' }
DMGuardPhase >> resolve [
	game applyGuard: (self valueOf: DMParkManagerRole ifNone: [ Dictionary new ])
]

{ #category : 'accessing' }
DMGuardPhase >> roles [
	^ { DMParkManagerRole }
]
