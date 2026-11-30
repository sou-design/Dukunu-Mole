Class {
	#name : 'DMPark',
	#superclass : 'CMSpatialEntityAggregate',
	#instVars : [
		'rules'
	],
	#category : 'DM-Model',
	#package : 'DM-Model'
}

{ #category : 'initialization' }
DMPark >> allows: anActivityClass [
	^ rules at: anActivityClass ifAbsent: [ true ]
]

{ #category : 'initialization' }
DMPark >> aspectDefault: look [
	<aspect>
	look
		borderColor: CMColor white;
		borderThickness: 0.08
]

{ #category : 'initialization' }
DMPark >> initialize [
	super initialize.
	rules := Dictionary new
]

{ #category : 'initialization' }
DMPark >> rules: aDictionary [
	rules := aDictionary
]
