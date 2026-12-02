Class {
	#name : 'DMActivitiesPhase',
	#superclass : 'CMGamePhase',
	#category : 'DM-Game-Phases',
	#package : 'DM-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
DMActivitiesPhase >> isPublic [
	^ true
]

{ #category : 'accessing' }
DMActivitiesPhase >> name [
	^ 'activities'
]

{ #category : 'accessing' }
DMActivitiesPhase >> planned [
	^ (self actions flatCollect: [ :each |
		each value collect: [ :card |
			Dictionary new
				at: 'team' put: each role communityColor;
				at: 'plot' put: (card at: 'plot');
				at: 'code' put: (card at: 'code');
				yourself ] ]) asArray
]

{ #category : 'accessing' }
DMActivitiesPhase >> plotsTakenByOthersThan: aPlayer [
	^ (self actions reject: [ :each | each player = aPlayer name ])
		flatCollect: [ :each |
			(each value select: [ :card | self takesWholePlot: card ])
				collect: [ :card | card at: 'plot' ] ]
]

{ #category : 'navigating' }
DMActivitiesPhase >> resolve [
	| model cards |
	model := game cormasModel.
	cards := OrderedCollection new.
	self actions do: [ :action |
		action value do: [ :card | cards add: (game communityOfRole: action role) -> card ] ].
	cards := (cards select: [ :each | (each value at: 'code') = 'skilledJob' ]) shuffled
		, (cards reject: [ :each | (each value at: 'code') = 'skilledJob' ]).
	cards do: [ :each |
		model activityClasses
			detect: [ :class | class code = (each value at: 'code') ]
			ifFound: [ :class | game place: class card: each value for: each key ] ]
]

{ #category : 'accessing' }
DMActivitiesPhase >> roles [
	^ DMCommunityRole subclasses
]

{ #category : 'accessing' }
DMActivitiesPhase >> submit: aValue from: aPlayer [
	| taken refused |
	taken := self plotsTakenByOthersThan: aPlayer.
	refused := aValue select: [ :card |
		(self takesWholePlot: card) and: [ taken includes: (card at: 'plot') ] ].
	refused ifNotEmpty: [
		aPlayer sendMessage: (Dictionary new
			at: 'type' put: 'taken';
			at: 'cards' put: refused asArray;
			yourself) ].
	^ super submit: (aValue reject: [ :card | refused includes: card ]) asArray from: aPlayer
]

{ #category : 'accessing' }
DMActivitiesPhase >> takesWholePlot: aCard [
	^ game cormasModel activityClasses anySatisfy: [ :class |
		class code = (aCard at: 'code') and: [ class sharesPlot not ] ]
]
