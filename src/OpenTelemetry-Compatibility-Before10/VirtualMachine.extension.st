Extension { #name : 'VirtualMachine' }

{ #category : '*OpenTelemetry-Compatibility-Before10' }
VirtualMachine >> operatingSystemName [
	"The name of the operating system the virtual machine runs on, as Pharo 10 answers it."

	^ self getSystemAttribute: 1001
]
