Class {
	#name : 'DMGame',
	#superclass : 'CMGame',
	#instVars : [
		'runnerPresenter'
	],
	#category : 'DM-Game',
	#package : 'DM-Game'
}

{ #category : 'as yet unclassified' }
DMGame >> applyGuard: aChoice [
	| model |
	model := self cormasModel.
	aChoice isEmpty ifTrue: [ ^ self ].
	(model
		inspect: (model cellAt: (aChoice at: 'guard'))
		fine: (aChoice at: 'fine' ifAbsent: [ 0 ])) = 'ok' ifFalse: [ ^ self ].
	(model inspection at: 'legal') ifTrue: [ ^ self ].
	(self reportOf: (model communityOfColor: (model inspection at: 'team')))
		at: 'controlled' put: true
]

{ #category : 'instance creation' }
DMGame >> availableRoles [
	^ super availableRoles reject: [ :each | each = DMCommunityRole ]
]

{ #category : 'testing' }
DMGame >> canCertify [
	^ self cormasModel hasPark and: [ #( 'park' 'activities' ) includes: self phase ]
]

{ #category : 'as yet unclassified' }
DMGame >> catchUp: aClient [
	aClient isConnected ifTrue: [ aClient sendMessage: (self stateFor: aClient) ]
]

{ #category : 'round 3' }
DMGame >> caught [
	| inspection |
	inspection := self cormasModel inspection.
	(inspection includesKey: 'legal') ifFalse: [ ^ 0 ].
	(inspection at: 'legal') ifTrue: [ ^ 0 ].
	^ 1
]

{ #category : 'as yet unclassified' }
DMGame >> cellStates [
	| model columns |
	model := self cormasModel.
	columns := model spaceModel numberOfColumns.
	^ (model cells collectWithIndex: [ :plot :index |
		| cover activity |
		cover := plot landCover.
		activity := model activities
			detect: [ :each | each plot == plot and: [ each class ~= DMEcoGuide ] ]
			ifNone: [ #none ].
		Dictionary new
			at: 'id' put: index;
			at: 'row' put: index - 1 // columns + 1;
			at: 'col' put: index - 1 \\ columns + 1;
			at: 'cover' put: cover code;
			at: 'coast' put: plot isCoast;
			at: 'low' put: (cover isForest ifTrue: [ cover lowValueTrees ] ifFalse: [ 0 ]);
			at: 'high' put: (cover isForest ifTrue: [ cover highValueTrees ] ifFalse: [ 0 ]);
			at: 'elevation' put: plot elevation;
			at: 'road' put: plot hasRoad;
			at: 'roadTo' put: (((model entitiesOfClass: DMRoad) select: [ :road | road from == plot ])
				collect: [ :road | model cells indexOf: road to ]) asArray;
			at: 'owner' put: (plot hasOwner ifTrue: [ plot owner color ] ifFalse: [ '' ]);
			at: 'cocoa' put: plot cocoaYear;
			at: 'activity' put: (activity = #none ifTrue: [ '' ] ifFalse: [ activity class code ]);
			at: 'activityTeam' put: (activity = #none ifTrue: [ '' ] ifFalse: [ activity community color ]);
			at: 'park' put: (model isInPark: plot);
			at: 'ecoGuides' put: ((model activities select: [ :each |
				each plot == plot and: [ each class = DMEcoGuide ] ]) collect: [ :each | each community color ]) asArray;
			yourself ]) asArray
]

{ #category : 'testing' }
DMGame >> certify: aValue [
	| model |
	model := self cormasModel.
	self canCertify ifFalse: [ ^ self ].
	model certify: (model communityOfColor: (aValue at: 'certify') asSymbol)
]

{ #category : 'as yet unclassified' }
DMGame >> communityOf: aClient [
	^ self communityOfRole: aClient role
]

{ #category : 'as yet unclassified' }
DMGame >> communityOfRole: aRole [
	^ self cormasModel communityOfColor: aRole communityColor
]

{ #category : 'as yet unclassified' }
DMGame >> communityState: aCommunity [
	^ Dictionary new
		at: 'color' put: aCommunity color;
		at: 'families' put: aCommunity families size;
		at: 'educated' put: aCommunity educatedCount;
		at: 'cash' put: aCommunity cash;
		at: 'debt' put: aCommunity debt;
		at: 'stock' put: aCommunity stock;
		at: 'foodNeed' put: aCommunity foodNeed;
		at: 'woodNeed' put: aCommunity woodNeed;
		at: 'report' put: (self shownReportOf: aCommunity);
		at: 'allowed' put: (aCommunity allowed collect: [ :c | c color ]) asArray;
		yourself
]

{ #category : 'round 3' }
DMGame >> createParkFrom: aDictionary [
	| model rules forbidden |
	model := self cormasModel.
	forbidden := aDictionary at: 'forbidden' ifAbsent: [ #() ].
	rules := Dictionary new.
	self parkActivityClasses do: [ :class |
		rules at: class put: (forbidden includes: class code) not ].
	^ model
		setPark: ((aDictionary at: 'park') collect: [ :id | model cellAt: id ])
		rules: rules
]

{ #category : 'initialization' }
DMGame >> initialize [
	super initialize.
	server := DMGameServer new.
	server game: self
]

{ #category : 'testing' }
DMGame >> isCommunityClient: aClient [
	^ aClient role isRole and: [ aClient role inheritsFrom: DMCommunityRole ]
]

{ #category : 'instance creation' }
DMGame >> maxRounds [
	^ 4
]

{ #category : 'as yet unclassified' }
DMGame >> numberOfRounds [
	^ self maxRounds
]

{ #category : 'as yet unclassified' }
DMGame >> optionsFor: aClient [
	| model options community taken |
	model := self cormasModel.
	options := OrderedCollection new.
	community := self communityOf: aClient.
	taken := self currentRound currentPhase plotsTakenByOthersThan: aClient.
	model cells doWithIndex: [ :plot :index |
		model activityClasses do: [ :class |
			((model reasonAgainst: class on: plot for: community) = 'ok'
				and: [ class sharesPlot or: [ (taken includes: index) not ] ]) ifTrue: [
				| option |
				option := Dictionary new
					at: 'plot' put: index;
					at: 'code' put: class code;
					at: 'label' put: class label;
					at: 'cost' put: (class costOn: plot);
					yourself.
				((class inheritsFrom: DMLogging)
					and: [ model hasPark and: [ class canHavePermitOn: plot ] ])
						ifTrue: [ option at: 'permit' put: (class permitCostOn: plot) ].
				options add: option ] ] ].
	^ options asArray
]

{ #category : 'as yet unclassified' }
DMGame >> ordersState [
	self phase = 'market' ifFalse: [ ^ #() ].
	^ self currentRound currentPhase orders
]

{ #category : 'round 3' }
DMGame >> parkActivityClasses [
	^ { DMHunting. DMGathering. DMHouseholdLogging. DMCommercialLogging }
]

{ #category : 'round 3' }
DMGame >> parkManagerState [
	| model |
	model := self cormasModel.
	^ Dictionary new
		at: 'canCreatePark' put: self phase = 'park';
		at: 'canCertify' put: self canCertify;
		at: 'caught' put: self caught;
		at: 'forbidden' put: ((self parkActivityClasses reject: [ :class | model isAllowedInPark: class ])
			collect: [ :class | class code ]) asArray;
		at: 'certificatesLeft' put: 3 - model certificatesIssued;
		at: 'teams' put: (model communities collect: [ :c |
			Dictionary new
				at: 'color' put: c color;
				at: 'educated' put: c educatedCount;
				at: 'cash' put: c cash;
				at: 'certificates' put: (model certificatesOf: c);
				yourself ]) asArray;
		yourself
]

{ #category : 'activities' }
DMGame >> permission: aDictionary from: aClient [
	| owner other |
	(self isCommunityClient: aClient) ifFalse: [ ^ self ].
	owner := self communityOf: aClient.
	other := self cormasModel communityOfColor: (aDictionary at: 'team') asSymbol.
	(aDictionary at: 'allow') = true
		ifTrue: [ owner allow: other ]
		ifFalse: [ owner refuse: other ].
	server publishState
]

{ #category : 'instance creation' }
DMGame >> phase [
	^ self phaseName
]

{ #category : 'as yet unclassified' }
DMGame >> phasesForRound: aNumber [
	| phases |
	phases := OrderedCollection new.
	phases add: (DMReadyPhase of: self).
	aNumber = 3 ifTrue: [ phases add: (DMParkPhase of: self) ].
	phases add: (DMActivitiesPhase of: self).
	aNumber >= 3 ifTrue: [ phases add: (DMGuardPhase of: self) ].
	phases
		add: (DMMarketPhase of: self);
		add: (DMResultsPhase of: self).
	^ phases
]

{ #category : 'activities' }
DMGame >> place: anActivityClass card: aCard for: aCommunity [
	| model activity |
	model := self cormasModel.
	(model place: anActivityClass on: (model cellAt: (aCard at: 'plot')) for: aCommunity) = 'ok'
		ifFalse: [ ^ self ].
	activity := model activities last.
	anActivityClass = DMHunting ifTrue: [ self report: activity animals huntedOn: (aCard at: 'plot') for: aCommunity ].
	anActivityClass = DMHouseholdLogging ifTrue: [ activity treeKind: (aCard at: 'tree' ifAbsent: [ 'low' ]) asSymbol ].
	(activity isLogging and: [ (aCard at: 'permit' ifAbsent: [ false ]) = true ]) ifTrue: [
		(self reportOf: aCommunity) at: 'permit' put: (model buyPermitFor: activity) ]
]

{ #category : 'as yet unclassified' }
DMGame >> plannedState [
	self phase = 'activities' ifFalse: [ ^ #() ].
	^ self currentRound currentPhase planned
]

{ #category : 'stepping ' }
DMGame >> proceed [
	super proceed.
	server publishState
]

{ #category : 'ui' }
DMGame >> refreshCormasUI [ 
	[ runnerPresenter defer: [ runnerPresenter updateAfterStep ] ]
		on: Error
		do: [ :e | Transcript showCr: 'Cormas window not refreshed: ' , e messageText ]

]

{ #category : 'activities' }
DMGame >> report: animals huntedOn: aPlotId for: aCommunity [
	| report |
	report := self reportOf: aCommunity.
	report
		at: 'hunting'
		put: ((report at: 'hunting' ifAbsent: [ #() ]) copyWith: (Dictionary new
			at: 'plot' put: aPlotId;
			at: 'animals' put: animals;
			yourself))
]

{ #category : 'initialization' }
DMGame >> resolveMarket: anActions [
	| model ordersByTeam |
	model := self cormasModel.
	ordersByTeam := Dictionary new.
	anActions do: [ :action | ordersByTeam at: (self communityOfRole: action role) put: action value ].
	server playingCommunities asSet do: [ :community |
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
		(self reportOf: community)
			at: 'loan' put: loan;
			at: 'needsMet' put: needsMet;
			at: 'health' put: (needsMet
				ifTrue: [ community payHealthAndEducation: (order at: 'health' ifAbsent: [ 0 ]) ]
				ifFalse: [ 0 ]) ]
]

{ #category : 'as yet unclassified' }
DMGame >> resolvePlacements: anActions [
	| model cards |
	model := self cormasModel.
	cards := OrderedCollection new.
	anActions do: [ :action |
		action value do: [ :card | cards add: (self communityOfRole: action role) -> card ] ].
]

{ #category : 'instance creation' }
DMGame >> round [
	^ self currentTimeStep + 1
]

{ #category : 'simulation runner - running' }
DMGame >> runStep [
	super runStep.
	server publishState
]

{ #category : 'accessing' }
DMGame >> runnerPresenter: aPresenter [
	runnerPresenter := aPresenter

]

{ #category : 'as yet unclassified' }
DMGame >> sentBy: aClient [
	self phase = 'activities' ifTrue: [ ^ self currentRound currentPhase valueOf: aClient role ifNone: [ #() ] ].
	self phase = 'market' ifTrue: [ ^ self currentRound currentPhase valueOf: aClient role ifNone: [ Dictionary new ] ].
	^ #()
]

{ #category : 'as yet unclassified' }
DMGame >> shownReportOf: aCommunity [
	| round |
	self isInLobby ifTrue: [ ^ Dictionary new ].
	round := (self phase = 'ready' and: [ self history size > 1 ])
		ifTrue: [ self history at: self history size - 1 ]
		ifFalse: [ self currentRound ].
	^ round resultsOf: aCommunity
]

{ #category : 'initialization' }
DMGame >> startGame [
	super startGame.
	self startRounds.
	server publishState
]

{ #category : 'initialization' }
DMGame >> startRound [
	| model |
	model := self cormasModel.
	self round > 1 ifTrue: [
		model communities do: [ :c | c addFamily: (model newEntity: DMFamily) ] ].
	model communities do: [ :c | c repayDebt ].
	self round = 3 ifTrue: [ model welcomeTourists: 3 ].
	self round = 4 ifTrue: [
	model welcomeTourists: model guided + 1.
	model urbanise ].
	model clearInspection.

]

{ #category : 'initialization' }
DMGame >> stateFor: aClient [
	| model state community |
	model := self cormasModel.
	state := Dictionary new
		at: 'type' put: 'state';
		at: 'phase' put: self phase;
		at: 'round' put: (self round min: self maxRounds);
		at: 'maxRounds' put: self maxRounds;
		at: 'prices' put: model sellPrices;
		at: 'buyPrices' put: model buyPrices;
		at: 'board' put: self cellStates;
		at: 'tourists' put: model tourists;
		at: 'guided' put: model guided;
		at: 'inspection' put: model inspection;
		at: 'planned' put: self plannedState;
		at: 'orders' put: self ordersState;
		yourself.
	(self isCommunityClient: aClient) ifTrue: [
		community := self communityOf: aClient.
		state
			at: 'community' put: (self communityState: community);
			at: 'options' put: (self phase = 'activities' ifTrue: [self optionsFor: aClient] ifFalse: [ #() ]);
			at: 'sent' put: (self sentBy: aClient) ].
	aClient role = DMParkManagerRole ifTrue: [
		state at: 'parkManager' put: self parkManagerState ].
	aClient role = DMGameMasterRole ifTrue: [
		state at: 'teams' put: (model communities collect: [ :c | self communityState: c ]) asArray ].
	^ state
]

{ #category : 'initialization' }
DMGame >> submit: aValue from: aClient [
	(aClient role = DMParkManagerRole and: [ aValue includesKey: 'certify' ])
		ifTrue: [ self certify: aValue ]
		ifFalse: [ super submit: aValue from: aClient ].
	server publishState
]
