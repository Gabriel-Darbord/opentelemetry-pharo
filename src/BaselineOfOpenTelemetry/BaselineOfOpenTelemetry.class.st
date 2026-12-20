Class {
	#name : 'BaselineOfOpenTelemetry',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfOpenTelemetry',
	#package : 'BaselineOfOpenTelemetry'
}

{ #category : 'baselines' }
BaselineOfOpenTelemetry >> baseline: spec [

	<baseline>
	spec for: #common do: [ self baselineCommon: spec ].

	spec for: #( 'pharo9.x' 'pharo10.x' 'pharo11.x' ) do: [ self baselineBefore12: spec ].
	spec for: #( 'pharo9.x' 'pharo10.x' ) do: [ self baselineBefore11: spec ].
	spec for: #( 'pharo9.x' ) do: [ self baselineBefore10: spec ].
	spec for: #( 'pharo12.x' 'pharo13.x' 'pharo14.x' 'pharo15.x' ) do: [ self baselinePharo12Plus: spec ].
	spec for: #( 'pharo14.x' 'pharo15.x' ) do: [
			spec package: 'OpenTelemetry-Compatibility-Pharo14Plus'.
			spec
				package: 'OpenTelemetry-Instrumentation-MetaLink'
				with: [ spec requires: #( 'OpenTelemetry-Instrumentation' 'OpenTelemetry-Compatibility-Pharo14Plus' ) ] ]
]

{ #category : 'baselines' }
BaselineOfOpenTelemetry >> baselineBefore10: spec [
	"What Pharo 10 added, on top of what Pharo 11 and 12 did."

	spec package: 'OpenTelemetry-Compatibility-Before10'.
	spec package: 'OpenTelemetry-Compatibility-Before11' with: [ spec requires: #( 'OpenTelemetry-Compatibility-Before10' ) ]
]

{ #category : 'baselines' }
BaselineOfOpenTelemetry >> baselineBefore11: spec [
	"What Pharo 11 added, on top of what Pharo 12 did."

	spec package: 'OpenTelemetry-Compatibility-Before11'.
	spec package: 'OpenTelemetry-Compatibility-Before12' with: [ spec requires: #( 'OpenTelemetry-Compatibility-Before11' ) ]
]

{ #category : 'baselines' }
BaselineOfOpenTelemetry >> baselineBefore12: spec [
	"What Pharo 12 renamed or added that the packages every group starts from use."

	spec
		package: 'OpenTelemetry-Compatibility-Before12';
		package: 'OpenTelemetry-Matchers' with: [ spec requires: #( 'OpenTelemetry-Compatibility-Before12' ) ];
		package: 'OpenTelemetry-SDK' with: [ spec requires: #( 'OpenTelemetry-Compatibility-Before12' ) ];
		package: 'OpenTelemetry-Exporters' with: [ spec requires: #( 'OpenTelemetry-Compatibility-Before12' ) ]
]

{ #category : 'baselines' }
BaselineOfOpenTelemetry >> baselineCommon: spec [

	spec baseline: 'GRPC' with: [ spec repository: 'github://Gabriel-Darbord/grpc-pharo:v0.1.0/src' ].
	spec baseline: 'PharoBackwardCompatibility' with: [ spec repository: 'github://jecisc/PharoBackwardCompatibility:v1.x.x/src' ].

	spec
		package: 'OpenTelemetry-Matchers';
		package: 'OpenTelemetry-SDK';
		package: 'OpenTelemetry-Instrumentation' with: [ spec requires: #( 'OpenTelemetry-Matchers' ) ];
		package: 'OpenTelemetry-Exporters';
		package: 'OpenTelemetry-Traces' with: [
				spec requires:
						#( 'OpenTelemetry-SDK' 'OpenTelemetry-Instrumentation' 'OpenTelemetry-Exporters' 'GRPC' 'PharoBackwardCompatibility' ) ];
		package: 'OpenTelemetry-Logs'
		with: [ spec requires: #( 'OpenTelemetry-SDK' 'OpenTelemetry-Traces' 'OpenTelemetry-Exporters' ) ];
		package: 'OpenTelemetry-Metrics'
		with: [ spec requires: #( 'OpenTelemetry-SDK' 'OpenTelemetry-Traces' 'OpenTelemetry-Exporters' ) ];
		package: 'OpenTelemetry-Autoconfigure' with: [
				spec requires:
						#( 'OpenTelemetry-SDK' 'OpenTelemetry-Instrumentation' 'OpenTelemetry-Exporters' 'OpenTelemetry-Traces'
						   'OpenTelemetry-Logs' 'OpenTelemetry-Metrics' ) ];
		package: 'OpenTelemetry-Instrumentation-MetaLink' with: [ spec requires: 'OpenTelemetry-Instrumentation' ];
		package: 'OpenTelemetry-Instrumentation-Tests' with: [
				spec requires:
						#( 'OpenTelemetry-SDK' 'OpenTelemetry-Instrumentation' 'OpenTelemetry-Exporters' 'OpenTelemetry-Traces'
						   'OpenTelemetry-Autoconfigure' ) ];
		package: 'OpenTelemetry-Instrumentation-IntegrationTests' with: [
				spec requires:
						#( 'OpenTelemetry-Autoconfigure' 'OpenTelemetry-Exporters' 'OpenTelemetry-Traces' 'OpenTelemetry-Logs' 'OpenTelemetry-Metrics'
						   'OpenTelemetry-Instrumentation-Tests' ) ];
		package: 'OpenTelemetry-Logs-IntegrationTests'
		with: [ spec requires: #( 'OpenTelemetry-Logs' 'OpenTelemetry-Instrumentation-IntegrationTests' ) ];
		package: 'OpenTelemetry-Metrics-IntegrationTests'
		with: [ spec requires: #( 'OpenTelemetry-Metrics' 'OpenTelemetry-Instrumentation-IntegrationTests' ) ];
		package: 'OpenTelemetry-Instrumentation-MetaLink-Tests'
		with: [ spec requires: #( 'OpenTelemetry-Instrumentation-Tests' 'OpenTelemetry-Instrumentation-MetaLink' ) ];
		package: 'OpenTelemetry-Logs-Tests'
		with: [ spec requires: #( 'OpenTelemetry-Logs' 'OpenTelemetry-Instrumentation-Tests' 'OpenTelemetry-Autoconfigure' ) ];
		package: 'OpenTelemetry-Metrics-Tests'
		with: [ spec requires: #( 'OpenTelemetry-Metrics' 'OpenTelemetry-Instrumentation-Tests' 'OpenTelemetry-Autoconfigure' ) ].

	spec
		group: 'traces' with: #( 'OpenTelemetry-Traces' );
		group: 'instrumentation' with: #( 'OpenTelemetry-Instrumentation-MetaLink' );
		group: 'logs' with: #( 'OpenTelemetry-Logs' );
		group: 'metrics' with: #( 'OpenTelemetry-Metrics' );
		group: 'autoconfigure' with: #( 'OpenTelemetry-Autoconfigure' );
		group: 'traces-tests' with: #( 'OpenTelemetry-Instrumentation-Tests' );
		group: 'instrumentation-tests' with: #( 'OpenTelemetry-Instrumentation-MetaLink-Tests' );
		group: 'logs-tests' with: #( 'OpenTelemetry-Logs-Tests' );
		group: 'metrics-tests' with: #( 'OpenTelemetry-Metrics-Tests' );
		group: 'core' with: #( 'traces' 'instrumentation' 'logs' 'metrics' 'autoconfigure' );
		group: 'tests' with: #( 'core' 'traces-tests' 'instrumentation-tests' 'logs-tests' 'metrics-tests' );
		group: 'integration-tests'
		with:
			#( 'OpenTelemetry-Instrumentation-IntegrationTests' 'OpenTelemetry-Logs-IntegrationTests' 'OpenTelemetry-Metrics-IntegrationTests' );
		group: 'default' with: #( 'core' );
		group: 'all' with: #( 'tests' 'integration-tests' )
]

{ #category : 'baselines' }
BaselineOfOpenTelemetry >> baselinePharo12Plus: spec [
	"MethodProxies are available for Pharo 12+"

	spec baseline: 'MethodProxies' with: [ spec repository: 'github://pharo-contributions/MethodProxies:v.2.0/src' ].

	spec
		package: 'OpenTelemetry-Compatibility-Pharo12Plus';
		package: 'OpenTelemetry-Instrumentation'
		with: [ spec requires: #( 'OpenTelemetry-Matchers' 'OpenTelemetry-Compatibility-Pharo12Plus' ) ];
		package: 'OpenTelemetry-Instrumentation-MethodProxy'
		with: [ spec requires: #( 'MethodProxies' 'OpenTelemetry-Instrumentation' ) ];
		package: 'OpenTelemetry-Instrumentation-MethodProxy-Tests'
		with: [ spec requires: #( 'OpenTelemetry-Instrumentation-Tests' 'OpenTelemetry-Instrumentation-MethodProxy' ) ].

	spec
		group: 'instrumentation' with: #( 'OpenTelemetry-Instrumentation-MetaLink' 'OpenTelemetry-Instrumentation-MethodProxy'
			   'OpenTelemetry-Compatibility-Pharo12Plus' );
		group: 'instrumentation-tests'
		with: #( 'OpenTelemetry-Instrumentation-MetaLink-Tests' 'OpenTelemetry-Instrumentation-MethodProxy-Tests' )
]
