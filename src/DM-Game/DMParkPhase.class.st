Class {
	#name : 'DMParkPhase',
	#superclass : 'CMGamePhase',
	#category : 'DM-Game-Phases',
	#package : 'DM-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
DMParkPhase >> accepts: aValue from: aPlayer [
	^ aValue includesKey: 'park'
]

{ #category : 'accessing' }
DMParkPhase >> name [
	^ 'park'
]

{ #category : 'accessing' }
DMParkPhase >> roles [
	^ { DMParkManagerRole }
]

{ #category : 'accessing' }
DMParkPhase >> submit: aValue from: aPlayer [
	| result |
	result := super submit: aValue from: aPlayer.
	result = 'ok' ifTrue: [ game createParkFrom: aValue ].
	^ result
]
