Class {
	#name : 'DMActivityTest',
	#superclass : 'DMModelTest',
	#category : 'DM-Model-Tests',
	#package : 'DM-Model-Tests'
}

{ #category : 'as yet unclassified' }
DMActivityTest >> keepTenPrimaryForests [
	(self plotAt: 2 at: 2) becomeForest: DMSecondaryForest low: 1 high: 0.
	(self plotAt: 2 at: 3) becomeForest: DMSecondaryForest low: 1 high: 0
]

{ #category : 'truncation and round off' }
DMActivityTest >> round: aRound [
	model simulationContext currentTimeStep: aRound - 1
]

{ #category : 'tests' }
DMActivityTest >> testCocoaAndCommercialWoodNeedATruck [
	self assert: DMCocoaProduction needsTruck.
	self assert: DMCommercialLogging needsTruck.
	self deny: DMHouseholdLogging needsTruck.
	self deny: DMFarming needsTruck
]

{ #category : 'as yet unclassified' }
DMActivityTest >> testCocoaCostsOneDobraOnlyTheFirstYearPlusTransport [
	| plot |
	plot := self plotAt: 5 at: 4.
	self assert: (DMCocoaProduction costOn: plot) equals: 1 + plot transportCost.
	plot cocoaYear: 2.
	self assert: (DMCocoaProduction costOn: plot) equals: plot transportCost
]

{ #category : 'as yet unclassified' }
DMActivityTest >> testCocoaNeedsASecondaryForestWithATree [
	self assert: (DMCocoaProduction canBePlacedOn: (self plotAt: 5 at: 4)).
	self deny: (DMCocoaProduction canBePlacedOn: (self plotAt: 5 at: 5)).
	self deny: (DMCocoaProduction canBePlacedOn: (self plotAt: 2 at: 2)).
	self deny: (DMCocoaProduction canBePlacedOn: (self plotAt: 6 at: 4))
]

{ #category : 'as yet unclassified' }
DMActivityTest >> testCocoaProducesOneThenThreeThenTwo [
	| plot blue |
	plot := self plotAt: 5 at: 4.
	blue := self team: #blue.
	blue earn: 20.
	#( 1 4 6 ) do: [ :total |
		self assert: (self place: DMCocoaProduction on: plot for: blue) equals: 'ok'.
		model produce.
		self assert: (blue amountOf: #cocoa) equals: total.
		model step ].
	self assert: plot cocoaYear equals: 0
]

{ #category : 'tests' }
DMActivityTest >> testCommercialLoggingFellsAllTreesAndGivesTheirWood [
	| plot blue |
	plot := self plotAt: 3 at: 7.
	blue := self team: #blue.
	blue earn: 20.
	self assert: (self place: DMCommercialLogging on: plot for: blue) equals: 'ok'.
	model produce.
	self assert: plot landCover trees isEmpty.
	self assert: (blue amountOf: #lowWood) equals: 1.
	self assert: (blue amountOf: #highWood) equals: 1
]

{ #category : 'tests' }
DMActivityTest >> testFarmingGivesOneVegetableWithTenPrimaryForestsOrFewer [
	| green |
	green := self team: #green.
	self keepTenPrimaryForests.
	self assert: model primaryForestCount equals: 10.
	self place: DMFarming on: (self plotAt: 6 at: 3) for: green.
	model produce.
	self assert: (green amountOf: #vegetables) equals: 1
]

{ #category : 'tests' }
DMActivityTest >> testFarmingGivesTwoVegetables [
	| green |
	green := self team: #green.
	self assert: (self place: DMFarming on: (self plotAt: 6 at: 3) for: green) equals: 'ok'.
	model produce.
	self assert: (green amountOf: #vegetables) equals: 2
]

{ #category : 'tests' }
DMActivityTest >> testFarmingOnlyOnFarmland [
	self assert: (DMFarming canBePlacedOn: (self plotAt: 6 at: 4)).
	self deny: (DMFarming canBePlacedOn: (self plotAt: 5 at: 4)).
	self deny: (DMFarming canBePlacedOn: (self plotAt: 2 at: 2))
]

{ #category : 'tests' }
DMActivityTest >> testGatheringGivesOneOnAnyForest [
	| blue |
	blue := self team: #blue.
	self assert: (self place: DMGathering on: (self plotAt: 2 at: 2) for: blue) equals: 'ok'.
	self assert: (self place: DMGathering on: (self plotAt: 5 at: 5) for: blue) equals: 'ok'.
	self deny: (DMGathering canBePlacedOn: (self plotAt: 6 at: 4)).
	model produce.
	self assert: (blue amountOf: #gathering) equals: 2
]

{ #category : 'tests' }
DMActivityTest >> testHouseholdLoggingCutsOneTreeAndGivesOneWood [
	| plot blue |
	plot := self plotAt: 4 at: 3.
	blue := self team: #blue.
	self assert: (self place: DMHouseholdLogging on: plot for: blue) equals: 'ok'.
	model produce.
	self assert: plot landCover trees size equals: 1.
	self assert: (blue amountOf: #householdWood) equals: 1
]

{ #category : 'tests' }
DMActivityTest >> testHouseholdLoggingCutsTheChosenTree [
	| plot |
	plot := self plotAt: 3 at: 7.
	self place: DMHouseholdLogging on: plot for: (self team: #blue).
	model activities last treeKind: #high.
	model produce.
	self assert: plot landCover highValueTrees equals: 0.
	self assert: plot landCover lowValueTrees equals: 1
]

{ #category : 'tests' }
DMActivityTest >> testHuntingDieChangesWithTenPrimaryForestsOrFewer [
	| plot |
	plot := self plotAt: 2 at: 4.
	self keepTenPrimaryForests.
	50 timesRepeat: [ self assert: ((model huntingRollOn: plot) between: 0 and: 2) ]
]

{ #category : 'tests' }
DMActivityTest >> testHuntingGivesTheRolledAnimals [
	| blue hunting |
	blue := self team: #blue.
	self place: DMHunting on: (self plotAt: 2 at: 4) for: blue.
	hunting := model activities last.
	model produce.
	self assert: (blue amountOf: #hunting) equals: hunting animals
]

{ #category : 'tests' }
DMActivityTest >> testHuntingGivesZeroToThreeOnPrimaryForest [
	| plot |
	plot := self plotAt: 2 at: 4.
	50 timesRepeat: [ self assert: ((model huntingRollOn: plot) between: 0 and: 3) ]
]

{ #category : 'tests' }
DMActivityTest >> testHuntingGivesZeroToTwoOnSecondaryForest [
	| plot |
	plot := self plotAt: 5 at: 4.
	50 timesRepeat: [ self assert: ((model huntingRollOn: plot) between: 0 and: 2) ]
]

{ #category : 'tests' }
DMActivityTest >> testLoggingNeedsTrees [
	self deny: (DMHouseholdLogging canBePlacedOn: (self plotAt: 5 at: 5)).
	self deny: (DMCommercialLogging canBePlacedOn: (self plotAt: 5 at: 5)).
	self assert: (DMHouseholdLogging canBePlacedOn: (self plotAt: 4 at: 3))
]

{ #category : 'tests' }
DMActivityTest >> testNotEnoughMoney [
	| blue |
	blue := self team: #blue.
	blue pay: blue cash.
	self assert: (self place: DMCocoaProduction on: (self plotAt: 5 at: 4) for: blue) equals: 'notEnoughMoney'
]

{ #category : 'tests' }
DMActivityTest >> testOneActivityPerPlotExceptTheCity [
	| blue green city |
	blue := self team: #blue.
	green := self team: #green.
	self assert: (self place: DMGathering on: (self plotAt: 2 at: 2) for: blue) equals: 'ok'.
	self assert: (self place: DMHunting on: (self plotAt: 2 at: 2) for: green) equals: 'plotTaken'.
	self round: 2.
	city := self plotAt: 8 at: 4.
	self assert: (self place: DMMotoTaxiDriver on: city for: blue) equals: 'ok'.
	self assert: (self place: DMMotoTaxiDriver on: city for: green) equals: 'ok'
]

{ #category : 'tests' }
DMActivityTest >> testOneFamilyPerCard [
	| blue |
	blue := self team: #blue.
	2 to: 4 do: [ :column |
		self assert: (self place: DMGathering on: (self plotAt: 2 at: column) for: blue) equals: 'ok' ].
	self assert: (self place: DMGathering on: (self plotAt: 2 at: 5) for: blue) equals: 'noFamilyLeft'
]

{ #category : 'tests' }
DMActivityTest >> testPlacingPaysTheCost [
	| blue plot |
	blue := self team: #blue.
	plot := self plotAt: 5 at: 4.
	self place: DMCocoaProduction on: plot for: blue.
	self assert: blue cash equals: 3 - (1 + plot transportCost)
]

{ #category : 'tests' }
DMActivityTest >> testSixTrucksAtMost [
	| blue yellow |
	blue := self team: #blue.
	yellow := self team: #yellow.
	model communities do: [ :team | team earn: 20 ].
	{ 3 @ 2. 4 @ 2. 4 @ 3 } do: [ :p |
		self assert: (self place: DMCocoaProduction on: (self plotAt: p x at: p y) for: blue) equals: 'ok' ].
	{ 4 @ 6. 5 @ 6. 5 @ 3 } do: [ :p |
		self assert: (self place: DMCocoaProduction on: (self plotAt: p x at: p y) for: yellow) equals: 'ok' ].
	self assert: model trucksInUse equals: 6.
	self assert: (self place: DMCocoaProduction on: (self plotAt: 5 at: 4) for: (self team: #green)) equals: 'noTruckLeft'
]

{ #category : 'tests' }
DMActivityTest >> testSkilledJobNeedsAnEducatedFamily [
	| blue city |
	self round: 2.
	blue := self team: #blue.
	city := self plotAt: 8 at: 4.
	self assert: (self place: DMSkilledJob on: city for: blue) equals: 'noFamilyLeft'.
	blue families first beEducated.
	self assert: (self place: DMSkilledJob on: city for: blue) equals: 'ok'
]

{ #category : 'tests' }
DMActivityTest >> testTownJobsFromRoundTwo [
	| city |
	city := self plotAt: 8 at: 4.
	self deny: (DMMotoTaxiDriver canBePlacedOn: city).
	self round: 2.
	self assert: (DMMotoTaxiDriver canBePlacedOn: city).
	self deny: (DMMotoTaxiDriver canBePlacedOn: (self plotAt: 6 at: 4))
]

{ #category : 'tests' }
DMActivityTest >> testTownJobsPayOneAndFour [
	| blue city |
	self round: 2.
	blue := self team: #blue.
	city := self plotAt: 8 at: 4.
	blue families first beEducated.
	self place: DMSkilledJob on: city for: blue.
	self place: DMMotoTaxiDriver on: city for: blue.
	model produce.
	self assert: blue cash equals: 3 + 4 + 1
]

{ #category : 'tests' }
DMActivityTest >> testTwoSkilledJobsPerRound [
	| city |
	self round: 2.
	city := self plotAt: 8 at: 4.
	model communities do: [ :team | team families do: [ :family | family beEducated ] ].
	self assert: (self place: DMSkilledJob on: city for: (self team: #blue)) equals: 'ok'.
	self assert: (self place: DMSkilledJob on: city for: (self team: #green)) equals: 'ok'.
	self assert: (self place: DMSkilledJob on: city for: (self team: #red)) equals: 'noSkilledJobLeft'
]

{ #category : 'tests' }
DMActivityTest >> testUnfarmedCocoaPlotKeepsAgeing [
	| plot |
	plot := self plotAt: 5 at: 4.
	self place: DMCocoaProduction on: plot for: (self team: #blue).
	model produce.
	model step.
	self assert: plot cocoaYear equals: 2.
	model step.
	self assert: plot cocoaYear equals: 3.
	model step.
	self assert: plot cocoaYear equals: 0
]
