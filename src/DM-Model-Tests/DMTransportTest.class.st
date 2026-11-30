Class {
	#name : 'DMTransportTest',
	#superclass : 'DMModelTest',
	#category : 'DM-Model-Tests',
	#package : 'DM-Model-Tests'
}

{ #category : 'tests' }
DMTransportTest >> testElevationDoesNotChangeTheTransportCost [
	| plot |
	plot := self plotAt: 5 at: 4.
	plot elevation: 3.
	self assert: plot transportCost equals: 3
]

{ #category : 'tests' }
DMTransportTest >> testOneDobraOnAPlotWithARoad [
	self assert: (self plotAt: 5 at: 3) transportCost equals: 1.
	self assert: (self plotAt: 7 at: 4) transportCost equals: 1
]

{ #category : 'tests' }
DMTransportTest >> testOneMoreDobraForEachPlotWithoutARoad [
	self assert: (self plotAt: 5 at: 4) transportCost equals: 2
]

{ #category : 'tests' }
DMTransportTest >> testTransportIsPaidOnlyForTruckActivities [
	| plot |
	plot := self plotAt: 5 at: 4.
	self assert: (DMGathering costOn: plot) equals: 0.
	self assert: (DMCommercialLogging costOn: plot) equals: plot transportCost
]
