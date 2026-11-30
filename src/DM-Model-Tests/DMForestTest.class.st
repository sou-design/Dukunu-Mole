Class {
	#name : 'DMForestTest',
	#superclass : 'DMModelTest',
	#category : 'DM-Model-Tests',
	#package : 'DM-Model-Tests'
}

{ #category : 'tests' }
DMForestTest >> testCocoaPlotDoesNotRegrow [
	| plot |
	plot := self plotAt: 5 at: 4.
	self place: DMCocoaProduction on: plot for: (self team: #blue).
	model produce.
	model step.
	self assert: plot landCover trees size equals: 1
]

{ #category : 'tests' }
DMForestTest >> testCocoaPlotInItsThirdYearDoesNotRegrow [
	| plot blue |
	plot := self plotAt: 5 at: 4.
	blue := self team: #blue.
	blue earn: 20.
	plot cocoaYear: 3.
	self assert: (self place: DMCocoaProduction on: plot for: blue) equals: 'ok'.
	model produce.
	model step.
	self assert: plot landCover trees size equals: 1
]

{ #category : 'tests' }
DMForestTest >> testCommercialLoggingTurnsPrimaryForestIntoSecondaryWithOneTree [
	| plot blue |
	plot := self plotAt: 4 at: 5.
	blue := self team: #blue.
	blue earn: 20.
	self place: DMCommercialLogging on: plot for: blue.
	model produce.
	model step.
	self assert: plot landCover class equals: DMSecondaryForest.
	self assert: plot landCover lowValueTrees equals: 1.
	self assert: plot landCover highValueTrees equals: 0
]

{ #category : 'tests' }
DMForestTest >> testHouseholdLoggingEmptyingPrimaryForestMakesSecondaryWithTwoTrees [
	| plot |
	plot := self plotAt: 4 at: 4.
	self place: DMHouseholdLogging on: plot for: (self team: #blue).
	model produce.
	model step.
	self assert: plot landCover class equals: DMSecondaryForest.
	self assert: plot landCover lowValueTrees equals: 2
]

{ #category : 'tests' }
DMForestTest >> testHuntingAndGatheringDoNotStopRegrowth [
	| plot |
	plot := self plotAt: 5 at: 4.
	self place: DMGathering on: plot for: (self team: #blue).
	model produce.
	model step.
	self assert: plot landCover lowValueTrees equals: 2
]

{ #category : 'tests' }
DMForestTest >> testLoggedPlotDoesNotRegrow [
	| plot |
	plot := self plotAt: 4 at: 3.
	self place: DMHouseholdLogging on: plot for: (self team: #blue).
	model produce.
	model step.
	self assert: plot landCover class equals: DMSecondaryForest.
	self assert: plot landCover trees size equals: 1
]

{ #category : 'tests' }
DMForestTest >> testPrimaryForestWithThreeHighValueTreesDoesNotGrow [
	| plot |
	plot := self plotAt: 2 at: 4.
	self assert: plot landCover highValueTrees equals: 3.
	model step.
	self assert: plot landCover trees size equals: 3
]

{ #category : 'tests' }
DMForestTest >> testPrimaryForestWithTreesLeftStaysPrimary [
	| plot |
	plot := self plotAt: 3 at: 7.
	self place: DMHouseholdLogging on: plot for: (self team: #blue).
	model produce.
	model step.
	self assert: plot landCover class equals: DMPrimaryForest.
	self assert: plot landCover trees size equals: 1
]

{ #category : 'tests' }
DMForestTest >> testSecondaryForestWithARoadAndATreeDoesNotGrow [
	| plot |
	plot := self plotAt: 5 at: 3.
	self assert: plot hasRoad.
	model step.
	self assert: plot landCover lowValueTrees equals: 1
]

{ #category : 'tests' }
DMForestTest >> testSecondaryForestWithARoadAndNoTreeGrows [
	| plot |
	plot := self plotAt: 5 at: 3.
	plot becomeForest: DMSecondaryForest low: 0 high: 0.
	model step.
	self assert: plot landCover lowValueTrees equals: 1
]

{ #category : 'tests' }
DMForestTest >> testThreeLowValueTreesBecomeOneHighValueTreeInPrimaryForest [
	| plot |
	plot := self plotAt: 3 at: 7.
	plot becomeForest: DMPrimaryForest low: 2 high: 1.
	model step.
	self assert: plot landCover lowValueTrees equals: 0.
	self assert: plot landCover highValueTrees equals: 2
]

{ #category : 'tests' }
DMForestTest >> testThreeLowValueTreesTurnSecondaryForestIntoPrimary [
	| plot |
	plot := self plotAt: 4 at: 3.
	self assert: plot landCover lowValueTrees equals: 2.
	model step.
	self assert: plot landCover class equals: DMPrimaryForest.
	self assert: plot landCover lowValueTrees equals: 0.
	self assert: plot landCover highValueTrees equals: 1
]

{ #category : 'tests' }
DMForestTest >> testUnusedForestGetsALowValueTree [
	| plot |
	plot := self plotAt: 5 at: 4.
	model step.
	self assert: plot landCover lowValueTrees equals: 2
]
