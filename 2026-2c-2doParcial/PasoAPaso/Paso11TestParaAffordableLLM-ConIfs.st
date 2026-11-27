!classDefinition: #CodingAgent category: #'IS1-2c2026-2doParcial'!
Object subclass: #CodingAgent
	instanceVariableNames: 'budget mcpServers llm context'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgent methodsFor: 'initialization' stamp: 'HAW 19/Nov/2026, 8:27:35 pm (UTC)'!
initializeBudgetOf: aBudget mcpServer: aMCPServers using: aLLM 
	
	budget := aBudget.
	mcpServers := aMCPServers.
	llm := aLLM.
	
	context := ''! !


!CodingAgent methodsFor: 'budget' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
assertHasBudget

	budget <= (0*dollar) ifTrue: [ self error: self class noBudgetToPromptErrorDescription ]! !

!CodingAgent methodsFor: 'budget' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
budget
	
	^budget! !


!CodingAgent methodsFor: 'prompting' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
prompt: aPrompt

	| response currentPrompt tools llmResponse |
	
	currentPrompt := aPrompt.
	tools := self toolNames.
	
	[ self assertHasBudget.
	
	llm class = CheapLLM 
		ifTrue: [ 
			llmResponse := llm prompt: (Array with: currentPrompt with: context with: tools).
			response := PromptResponse 
				cost: llmResponse first 
				nextPrompt: llmResponse second 
				toolsToExecute: llmResponse third ].
	llm class = AffordableLLM 
		ifTrue: [ 
			llmResponse := llm responseOf: (String streamContents: [:stream |
				stream nextPutAll: currentPrompt; newLine; nextPutAll: context; newLine; nextPutAll: tools; newLine ]).
			response := PromptResponse 
				cost: (llmResponse at: #cost) 
				nextPrompt: (llmResponse at: #answer)
				toolsToExecute: (llmResponse at: #tools) ].
	
	budget := budget - response cost.
	self executeToolsOf: response.
	context := context, currentPrompt.
	
	currentPrompt := response nextPrompt.
	llm class = CheapLLM 
		ifTrue: [ llm stopsOn: currentPrompt ]
		ifFalse: [ llm hasFinshed: currentPrompt ] ] whileFalse! !


!CodingAgent methodsFor: 'tools' stamp: 'HAW 19/Nov/2026, 8:28:25 pm (UTC)'!
executeToolNamed: aCompleteToolNamed with: aPrompt

	| mcpServerName toolToExecuteComponents |
	
	toolToExecuteComponents := aCompleteToolNamed substringsSeparatedBy: $/.
	mcpServerName := toolToExecuteComponents first.
	(mcpServers detect: [:mcpServer |  mcpServer isNamed: mcpServerName ])
		executeToolNamed: toolToExecuteComponents second with: aPrompt! !

!CodingAgent methodsFor: 'tools' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
executeToolsOf: response

	| toolsToExecute prompt |
	
	toolsToExecute := response toolsToExecute.
	toolsToExecute isEmpty ifTrue: [ ^self ].
	
	prompt := response nextPrompt.
	(toolsToExecute substringsSeparatedBy: $,) 
		do: [ :aCompleteToolNamed | self executeToolNamed: aCompleteToolNamed with: prompt]! !

!CodingAgent methodsFor: 'tools' stamp: 'HAW 19/Nov/2026, 8:28:04 pm (UTC)'!
toolNames

	^ String streamContents: [ :stream | 
		mcpServers 
			do: [ :mcpServer | mcpServer writeToolNamesOn: stream ]
			separatedBy: [ stream nextPut: $, ]]! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgent class' category: #'IS1-2c2026-2doParcial'!
CodingAgent class
	instanceVariableNames: ''!

!CodingAgent class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
budgetOf: aBudget mcpServer: aMCPServers using: aLLM 

	^self new initializeBudgetOf: aBudget mcpServer: aMCPServers using: aLLM! !


!CodingAgent class methodsFor: 'error description' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
noBudgetToPromptErrorDescription
	
	^'There is not enough money to prompt the LLM'! !


!classDefinition: #CodingAgentMCPServer category: #'IS1-2c2026-2doParcial'!
Object subclass: #CodingAgentMCPServer
	instanceVariableNames: 'name tools'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgentMCPServer methodsFor: 'initialization' stamp: 'HAW 19/Nov/2026, 8:27:49 pm (UTC)'!
initializeNamed: aName withTools: aTools 
	
	name := aName.
	tools := aTools! !


!CodingAgentMCPServer methodsFor: 'tools' stamp: 'HAW 19/Nov/2026, 8:28:24 pm (UTC)'!
executeToolNamed: aToolName with: aPrompt 
	
	| toolToExecute |
	
	toolToExecute := tools detect: [:aTool | aTool isNamed: aToolName ].
	
	toolToExecute execute: aPrompt! !

!CodingAgentMCPServer methodsFor: 'tools' stamp: 'HAW 19/Nov/2026, 8:28:04 pm (UTC)'!
writeToolNamesOn: aStream

	tools 
		do: [ :aTool | aStream nextPutAll: name; nextPut: $/; nextPutAll: aTool name]
		separatedBy: [ aStream nextPut: $, ]! !


!CodingAgentMCPServer methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:28:25 pm (UTC)'!
isNamed: aName

	^name = aName! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgentMCPServer class' category: #'IS1-2c2026-2doParcial'!
CodingAgentMCPServer class
	instanceVariableNames: ''!

!CodingAgentMCPServer class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:27:49 pm (UTC)'!
named: aName withTools: aTools 
	
	^self new initializeNamed: aName withTools: aTools! !


!classDefinition: #MCPServerTool category: #'IS1-2c2026-2doParcial'!
Object subclass: #MCPServerTool
	instanceVariableNames: 'name block'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!MCPServerTool methodsFor: 'initialization' stamp: 'HAW 19/Nov/2026, 8:27:49 pm (UTC)'!
initializeNamed: aName executing: aBlock 
	
	name := aName.
	block := aBlock! !


!MCPServerTool methodsFor: 'name' stamp: 'HAW 19/Nov/2026, 8:28:24 pm (UTC)'!
isNamed: toolNameToExecute 
	
	^name = toolNameToExecute! !

!MCPServerTool methodsFor: 'name' stamp: 'HAW 19/Nov/2026, 8:27:49 pm (UTC)'!
name
	
	^name! !


!MCPServerTool methodsFor: 'executing' stamp: 'HAW 19/Nov/2026, 8:28:24 pm (UTC)'!
execute: aPrompt 
	
	block value: aPrompt! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'MCPServerTool class' category: #'IS1-2c2026-2doParcial'!
MCPServerTool class
	instanceVariableNames: ''!

!MCPServerTool class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:27:49 pm (UTC)'!
named: aName executing: aBlock 
	
	^self new initializeNamed: aName executing: aBlock! !


!classDefinition: #PromptResponse category: #'IS1-2c2026-2doParcial'!
Object subclass: #PromptResponse
	instanceVariableNames: 'cost nextPrompt toolsToExecute'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!PromptResponse methodsFor: 'initialization' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
initializeCost: aCost nextPrompt: aNextPrompt toolsToExecute: aToolsToExecute 
	
	cost := aCost.
	nextPrompt := aNextPrompt.
	toolsToExecute := aToolsToExecute! !


!PromptResponse methodsFor: 'accessing' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
cost
	
	^cost! !

!PromptResponse methodsFor: 'accessing' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
nextPrompt
	
	^nextPrompt! !

!PromptResponse methodsFor: 'accessing' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
toolsToExecute
	
	^toolsToExecute! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'PromptResponse class' category: #'IS1-2c2026-2doParcial'!
PromptResponse class
	instanceVariableNames: ''!

!PromptResponse class methodsFor: 'instance creation' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
cost: aCost nextPrompt: aNextPrompt toolsToExecute: aToolsToExecute 
	
	^self new initializeCost: aCost nextPrompt: aNextPrompt toolsToExecute: aToolsToExecute! !


!classDefinition: #AgenticCodeTest category: #'IS1-2c2026-2doParcial'!
TestCase subclass: #AgenticCodeTest
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
test01_CannotPromptWhenThereIsNoBudget

	| agent |
	
	agent := CodingAgent 
		budgetOf: 0*dollar 
		mcpServer: #() 
		using: (CheapLLM answers: (Array with: 'something')).
	
	self 
		should: [ agent prompt: 'hello' ]
		raise: Error - MessageNotUnderstood 
		withExceptionDo: [ :anError |
			self assert: anError messageText equals: CodingAgent noBudgetToPromptErrorDescription.
			self assertBudgetOf: agent is: 0*dollar ]! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:27:14 pm (UTC)'!
test02_CostForOnePromptIsTheExpected

	| agent llm |
	
	llm := CheapLLM answers: (Array with: '').
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: #() 
		using: llm.
	
	agent prompt: 'hello'.
	
	self assertBudgetOf: agent is: 10*dollar - (llm costOfPrompt: 'hello')! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:27:25 pm (UTC)'!
test03_CostForMoreThanOnePromptIsTheExpected

	| agent llm |
	
	llm := CheapLLM answers: (Array with: 'continue' with: '').
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: #() 
		using: llm.
	
	agent prompt: 'hello'.
	
	self assertBudgetOf: agent is: 10*dollar - (llm costOfPrompt: 'hello') - (llm costOfPrompt: 'continue') - (llm costOfContext: 'hello')! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:27:25 pm (UTC)'!
test04_CannotPromptAfterPromptingWhenThereIsNoBudget

	| agent llm |
	
	llm := CheapLLM answers: (Array with: 'continue' with: '').
	agent := CodingAgent 
		budgetOf: 0.0001*dollar 
		mcpServer: #() 
		using: llm.
	
	self 
		should: [ agent prompt: 'hello' ]
		raise: Error - MessageNotUnderstood 
		withExceptionDo: [ :anError |
			self assert: anError messageText equals: CodingAgent noBudgetToPromptErrorDescription.
			self assertBudgetOf: agent is: 0.0001*dollar - (llm costOfPrompt: 'hello') ]! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:27:35 pm (UTC)'!
test05_ConxtextIsConcatenatedBetweenDifferentPrompts

	| agent llm |
	
	llm := CheapLLM answers: (Array with: '' with: '').
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: #() 
		using: llm.
	
	agent prompt: 'hello'.
	agent prompt: 'bye'.
	
	self assertBudgetOf: agent is: 10*dollar - (llm costOfPrompt: 'hello') - (llm costOfPrompt: 'bye') - (llm costOfContext: 'hello')! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:27:49 pm (UTC)'!
test06_CostOfOneToolOfOneMCPServerIsTheExpected

	| agent llm evaluateTool smallalktMCPServer |
	
	llm := CheapLLM answers: (Array with: '').
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self assertBudgetOf: agent is: 10*dollar - (llm costOfPrompt: 'hello') - (llm costOfTools: 'Smalltalk/evaluate')! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:28:04 pm (UTC)'!
test07_CostOfMoreThatOneToolWithOneMCPServerIsTheExpected

	| agent llm evaluateTool smallalktMCPServer debugTool |
	
	llm := CheapLLM answers: (Array with: '').
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | ].
	debugTool := MCPServerTool named: 'debug' executing: [ :prompt | ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool with: debugTool).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self assertBudgetOf: agent is: 10*dollar - (llm costOfPrompt: 'hello') - (llm costOfTools: 'Smalltalk/evaluate,Smalltalk/debug')! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:28:04 pm (UTC)'!
test08_CostOfMoreThanOneMPCServerIsTheExpected

	| agent llm evaluateTool smallalktMCPServer debugTool fileSystemMCPServer readFile |
	
	llm := CheapLLM answers: (Array with: '').
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | ].
	debugTool := MCPServerTool named: 'debug' executing: [ :prompt | ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool with: debugTool).
	readFile := MCPServerTool named: 'readFile' executing: [ :prompt | ].
	fileSystemMCPServer := CodingAgentMCPServer named: 'FileSystem' withTools: (Array with: readFile).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer with: fileSystemMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self assertBudgetOf: agent is: 10*dollar - (llm costOfPrompt: 'hello') - (llm costOfTools: 'Smalltalk/evaluate,Smalltalk/debug,FileSystem/readFile')! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 20/Nov/2026, 1:51:12 am (UTC)'!
test09_OneToolToExecuteIsExecuted

	| agent llm evaluateTool smallalktMCPServer evaluateToolExecuted debugTool debugToolExecuted |
	
	llm := CheapLLM answers: (Array with: '') toolsToExecute: (Array with: 'Smalltalk/evaluate').
	evaluateToolExecuted := false.
	debugToolExecuted := false.
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | evaluateToolExecuted := true ].
	debugTool := MCPServerTool named: 'debug' executing: [ :prompt | debugToolExecuted := true ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool with: debugTool).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self assert: evaluateToolExecuted.
	self deny: debugToolExecuted! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 20/Nov/2026, 1:53:39 am (UTC)'!
test10_ToolsOfDifferentMCPServersAreExecuted

	| agent llm evaluateTool smallalktMCPServer evaluateToolExecuted readFileTool readFileExecuted fileSystemMCPServer |
	
	llm := CheapLLM answers: (Array with: '') toolsToExecute: (Array with: 'Smalltalk/evaluate,FileSystem/readFile').
	evaluateToolExecuted := false.
	readFileExecuted := false.
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | evaluateToolExecuted := true ].
	readFileTool := MCPServerTool named: 'readFile' executing: [ :prompt | readFileExecuted := true ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool).
	fileSystemMCPServer := CodingAgentMCPServer named: 'FileSystem' withTools: (Array with: readFileTool).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer with: fileSystemMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self assert: evaluateToolExecuted.
	self assert: readFileExecuted! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 20/Nov/2026, 1:38:59 am (UTC)'!
test11_CanPromptToAffordableLLM

	| agent llm evaluateTool smallalktMCPServer evaluateToolExecuted |
	
	llm := AffordableLLM answers: (Array with: 'continue' with: 'stop') toolsToExecute: (Array with: 'Smalltalk/evaluate' with: '').
	evaluateToolExecuted := false.
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | evaluateToolExecuted := true ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self assertBudgetOf: agent is: 10*dollar - ((llm costOfPrompt: 'hello') + (llm costOfContext: '') + (llm costOfTools: 'Smalltalk/evaluate')) - 
		((llm costOfPrompt: 'continue') + (llm costOfContext: 'hello') + (llm costOfTools: 'Smalltalk/evaluate')).
	self assert: evaluateToolExecuted! !


!AgenticCodeTest methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
assertBudgetOf: agent is: anExpectedBudget

	self assert: (agent budget - anExpectedBudget) abs < (0.001*dollar)! !
