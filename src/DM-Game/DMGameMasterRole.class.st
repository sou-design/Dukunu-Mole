Class {
	#name : 'DMGameMasterRole',
	#superclass : 'CMGameRole',
	#category : 'DM-Game',
	#package : 'DM-Game'
}

{ #category : 'testing' }
DMGameMasterRole class >> isGameMaster [
	^ true

]

{ #category : 'as yet unclassified' }
DMGameMasterRole class >> roleName [
	^ 'GameMaster'
]
