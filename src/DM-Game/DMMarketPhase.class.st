Class {
	#name : 'DMMarketPhase',
	#superclass : 'CMGamePhase',
	#category : 'DM-Game-Phases',
	#package : 'DM-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
DMMarketPhase >> accepts: aValue from: aPlayer [
	^ aValue includesKey: 'park'
]

{ #category : 'accessing' }
DMMarketPhase >> isPublic [
	^ true
]

{ #category : 'accessing' }
DMMarketPhase >> name [
	^ 'market'
]

{ #category : 'accessing' }
DMMarketPhase >> orders [
	^ (self actions collect: [ :each |
		Dictionary new
			at: 'team' put: each role communityColor;
			at: 'order' put: each value;
			yourself ]) asArray
]

{ #category : 'accessing' }
DMMarketPhase >> resolve [
	| model ordersByTeam |
	model := game cormasModel.
	ordersByTeam := Dictionary new.
	self actions do: [ :action | ordersByTeam at: (game communityOfRole: action role) put: action value ].
	game server playingCommunities asSet do: [ :community |
		| order foodShort woodShort loan needsMet |
		order := ordersByTeam at: community ifAbsent: [ Dictionary new ].
		(order at: 'sell' ifAbsent: [ Dictionary new ]) keysAndValuesDo: [ :resource :n |
			(model sellPrices includesKey: resource asSymbol) ifTrue: [ community sell: n of: resource asSymbol ] ].
		community sell: (community amountOf: #cocoa) of: #cocoa.
		(order at: 'buy' ifAbsent: [ Dictionary new ]) keysAndValuesDo: [ :resource :n |
			(model buyPrices includesKey: resource asSymbol) ifTrue: [ community buy: n of: resource asSymbol ] ].
		foodShort := community foodNeed - community foodAvailable max: 0.
		woodShort := community woodNeed - community woodAvailable max: 0.
		loan := foodShort * (model buyPrices at: #chicken)
			+ (woodShort * (model buyPrices at: #importedWood)) > community cash.
		loan ifTrue: [ community takeLoan ].
		community buy: foodShort of: #chicken.
		community buy: woodShort of: #importedWood.
		needsMet := community meetNeeds.
		(game reportOf: community)
			at: 'loan' put: loan;
			at: 'needsMet' put: needsMet;
			at: 'health' put: (needsMet
				ifTrue: [ community payHealthAndEducation: (order at: 'health' ifAbsent: [ 0 ]) ]
				ifFalse: [ 0 ]) ]
]

{ #category : 'accessing' }
DMMarketPhase >> roles [
	^ { DMParkManagerRole }
]

{ #category : 'accessing' }
DMMarketPhase >> start [
	game cormasModel produce
]

{ #category : 'accessing' }
DMMarketPhase >> submit: aValue from: aPlayer [
	| result |
	result := super submit: aValue from: aPlayer.
	result = 'ok' ifTrue: [ game createParkFrom: aValue ].
	^ result
]
