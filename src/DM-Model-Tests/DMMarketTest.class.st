Class {
	#name : 'DMMarketTest',
	#superclass : 'DMModelTest',
	#category : 'DM-Model-Tests',
	#package : 'DM-Model-Tests'
}

{ #category : 'tests' }
DMMarketTest >> testBuyPrices [
	self assert: (model buyPrices at: #chicken) equals: 2.
	self assert: (model buyPrices at: #importedWood) equals: 6
]

{ #category : 'tests' }
DMMarketTest >> testBuyingIsLimitedByCash [
	| blue |
	blue := self team: #blue.
	self assert: (blue buy: 5 of: #chicken) equals: 1.
	self assert: blue cash equals: 1.
	self assert: (blue amountOf: #chicken) equals: 1
]

{ #category : 'tests' }
DMMarketTest >> testCocoaCannotBeConsumed [
	| blue |
	blue := self team: #blue.
	self deny: (blue foodResources includes: #cocoa).
	self deny: (blue woodResources includes: #cocoa)
]

{ #category : 'tests' }
DMMarketTest >> testFoodNeedIsOnePerFamily [
	| blue |
	blue := self team: #blue.
	self assert: blue foodNeed equals: 3.
	blue addFamily: (model newEntity: DMFamily).
	self assert: blue foodNeed equals: 4
]

{ #category : 'tests' }
DMMarketTest >> testHealthAndEducationCostOnePerFamily [
	| blue |
	blue := self team: #blue.
	self assert: (blue payHealthAndEducation: 2) equals: 2.
	self assert: blue cash equals: 1.
	self assert: blue educatedCount equals: 2
]

{ #category : 'tests' }
DMMarketTest >> testHouseholdWoodCannotBeSold [
	self deny: (model sellPrices includesKey: #householdWood)
]

{ #category : 'tests' }
DMMarketTest >> testLoanGivesThreeAndCostsFourNextRound [
	| blue |
	blue := self team: #blue.
	blue takeLoan.
	self assert: blue cash equals: 6.
	self assert: blue debt equals: 4.
	blue repayDebt.
	self assert: blue cash equals: 2.
	self assert: blue debt equals: 0
]

{ #category : 'tests' }
DMMarketTest >> testNeedsAreMetWithEnoughFoodAndWood [
	| blue |
	blue := self team: #blue.
	blue add: 2 of: #vegetables.
	blue add: 1 of: #gathering.
	blue add: 1 of: #householdWood.
	self assert: blue meetNeeds.
	self assert: blue foodAvailable equals: 0.
	self assert: blue woodAvailable equals: 0
]

{ #category : 'tests' }
DMMarketTest >> testNeedsAreNotMetWithoutWood [
	| blue |
	blue := self team: #blue.
	blue add: 3 of: #vegetables.
	self deny: blue meetNeeds
]

{ #category : 'tests' }
DMMarketTest >> testSellPrices [
	| prices |
	prices := model sellPrices.
	self assert: (prices at: #vegetables) equals: 2.
	self assert: (prices at: #gathering) equals: 1.
	self assert: (prices at: #hunting) equals: 1.
	self assert: (prices at: #cocoa) equals: 5.
	self assert: (prices at: #lowWood) equals: 3.
	self assert: (prices at: #highWood) equals: 7
]

{ #category : 'tests' }
DMMarketTest >> testSellingGivesCash [
	| blue |
	blue := self team: #blue.
	blue add: 2 of: #vegetables.
	self assert: (blue sell: 5 of: #vegetables) equals: 2.
	self assert: blue cash equals: 7.
	self assert: (blue amountOf: #vegetables) equals: 0
]

{ #category : 'tests' }
DMMarketTest >> testWoodNeedIsOneThenTwoFromRoundThree [
	| blue |
	blue := self team: #blue.
	self assert: blue woodNeed equals: 1.
	self round: 2.
	self assert: blue woodNeed equals: 1.
	self round: 3.
	self assert: blue woodNeed equals: 2
]
