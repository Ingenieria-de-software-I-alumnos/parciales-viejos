!classDefinition: #CodingAgent category: #'IS1-2c2026-2doParcial'!
Object subclass: #CodingAgent
	instanceVariableNames: 'budget mcpServers llm context'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgent methodsFor: 'initialization' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
initializeBudgetOf: aBudget mcpServer: aMCPServers using: aLLM 
	
	budget := aBudget.
	mcpServers := aMCPServers.
	llm := CodingAgentToLLMAdapter for: aLLM.
	
	context := ''! !


!CodingAgent methodsFor: 'budget' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
assertHasBudget

	budget <= (0*dollar) ifTrue: [ self error: self class noBudgetToPromptErrorDescription ]! !

!CodingAgent methodsFor: 'budget' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
budget
	
	^budget! !

!CodingAgent methodsFor: 'budget' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
reduceBudgetBy: aCost

	budget := budget - aCost! !


!CodingAgent methodsFor: 'prompting' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
prompt: aPrompt

	| response currentPrompt  tools |
	
	currentPrompt := aPrompt.
	tools := self toolNames.
	
	[ self assertHasBudget.
	
	response := llm prompt: currentPrompt context: context tools: tools.
	self
		reduceBudgetBy: response cost;
		executeToolsOf: response;
		increaseContextWith: currentPrompt.
	
	currentPrompt := response nextPrompt.
	llm shouldStopOn: currentPrompt ] whileFalse! !


!CodingAgent methodsFor: 'tools' stamp: 'HAW 19/Nov/2026, 8:28:25 pm (UTC)'!
executeToolNamed: aCompleteToolNamed with: aPrompt

	| mcpServerName toolToExecuteComponents |
	
	toolToExecuteComponents := aCompleteToolNamed substringsSeparatedBy: $/.
	mcpServerName := toolToExecuteComponents first.
	(mcpServers detect: [:mcpServer |  mcpServer isNamed: mcpServerName ])
		executeToolNamed: toolToExecuteComponents second with: aPrompt! !

!CodingAgent methodsFor: 'tools' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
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


!CodingAgent methodsFor: 'context' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
increaseContextWith: currentPrompt

	^ context := context, currentPrompt! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgent class' category: #'IS1-2c2026-2doParcial'!
CodingAgent class
	instanceVariableNames: ''!

!CodingAgent class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:30:01 pm (UTC)'!
budgetOf: aBudget mcpServer: aMCPServers using: aLLM 

	self assertMCPServersAreUnique: aMCPServers.
	
	^self new initializeBudgetOf: aBudget mcpServer: aMCPServers using: aLLM! !


!CodingAgent class methodsFor: 'error description' stamp: 'HAW 19/Nov/2026, 8:30:01 pm (UTC)'!
mcpServerNamesMustBeUniqueErrorDescription
	
	^'MCP server names must be unique'! !

!CodingAgent class methodsFor: 'error description' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
noBudgetToPromptErrorDescription
	
	^'There is not enough money to prompt the LLM'! !


!CodingAgent class methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:30:01 pm (UTC)'!
assertMCPServersAreUnique: aMCPServers

	^ (aMCPServers collect: [:aMCPServer | aMCPServer name]) asSet size = aMCPServers size 
		ifFalse: [ self error: self mcpServerNamesMustBeUniqueErrorDescription ]! !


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

!CodingAgentMCPServer methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:30:01 pm (UTC)'!
name
	
	^name! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgentMCPServer class' category: #'IS1-2c2026-2doParcial'!
CodingAgentMCPServer class
	instanceVariableNames: ''!

!CodingAgentMCPServer class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
named: aName withTools: aTools 
	
	self assertNameIsNotBlanks: aName.
	self assertHasTools: aTools.
	self assertToolsAreUnique: aTools.
	
	^self new initializeNamed: aName withTools: aTools! !


!CodingAgentMCPServer class methodsFor: 'error description' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
invalidNameErrorDescription
	
	^'MCP server name cannot be empty'! !

!CodingAgentMCPServer class methodsFor: 'error description' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
mcpServerMustHaveToolsErrorDescription
	
	^'MCP server must have tools'! !

!CodingAgentMCPServer class methodsFor: 'error description' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
toolNamesMustBeUniqueErrorDescription
	
	^'Tool names must be unique'! !


!CodingAgentMCPServer class methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
assertHasTools: aTools

	^ aTools isEmpty ifTrue: [ self error: self mcpServerMustHaveToolsErrorDescription ]! !

!CodingAgentMCPServer class methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
assertNameIsNotBlanks: aName

	^ aName withBlanksTrimmed isEmpty ifTrue: [ self error: self invalidNameErrorDescription ]! !

!CodingAgentMCPServer class methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
assertToolsAreUnique: aTools

	^ (aTools collect: [ :aTool | aTool name ]) asSet size = aTools size ifFalse: [ self error: self toolNamesMustBeUniqueErrorDescription ]! !


!classDefinition: #CodingAgentToLLMAdapter category: #'IS1-2c2026-2doParcial'!
Object subclass: #CodingAgentToLLMAdapter
	instanceVariableNames: 'llm'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgentToLLMAdapter methodsFor: 'initialization' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
initializeAdapting: aLLM 
	
	llm := aLLM! !


!CodingAgentToLLMAdapter methodsFor: 'prompting' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
prompt: prompt context: context tools: tools

	self subclassResponsibility! !


!CodingAgentToLLMAdapter methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
shouldStopOn: prompt

	self subclassResponsibility! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgentToLLMAdapter class' category: #'IS1-2c2026-2doParcial'!
CodingAgentToLLMAdapter class
	instanceVariableNames: ''!

!CodingAgentToLLMAdapter class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
adapting: aLLM 
	
	^self new initializeAdapting: aLLM! !

!CodingAgentToLLMAdapter class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
for: aLLM 
	
	^(self subclasses detect: [ :anLLMAdapterClass | anLLMAdapterClass isFor: aLLM ]) adapting: aLLM! !


!CodingAgentToLLMAdapter class methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
isFor: aLLM

	self subclassResponsibility! !


!classDefinition: #CodingAgentToAffordableLLMAdapter category: #'IS1-2c2026-2doParcial'!
CodingAgentToLLMAdapter subclass: #CodingAgentToAffordableLLMAdapter
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgentToAffordableLLMAdapter methodsFor: 'prompting' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
prompt: prompt context: context tools: tools 
	
	| llmResponse |
	
	llmResponse := llm responseOf: (String streamContents: [:stream |
			stream nextPutAll: prompt; newLine; nextPutAll: context; newLine; nextPutAll: tools; newLine ]).
		
	^ PromptResponse 
			cost: (llmResponse at: #cost) 
			nextPrompt: (llmResponse at: #answer)
			toolsToExecute: (llmResponse at: #tools)! !


!CodingAgentToAffordableLLMAdapter methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
shouldStopOn: prompt 
	
	^llm hasFinshed: prompt! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgentToAffordableLLMAdapter class' category: #'IS1-2c2026-2doParcial'!
CodingAgentToAffordableLLMAdapter class
	instanceVariableNames: ''!

!CodingAgentToAffordableLLMAdapter class methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
isFor: aLLM 
	
	^aLLM isKindOf: AffordableLLM! !


!classDefinition: #CodingAgentToCheapLLMAdapter category: #'IS1-2c2026-2doParcial'!
CodingAgentToLLMAdapter subclass: #CodingAgentToCheapLLMAdapter
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgentToCheapLLMAdapter methodsFor: 'prompting' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
prompt: prompt context: context tools: tools 
	
	| llmResponse |
	
	llmResponse := llm prompt: (Array with: prompt with: context with: tools).
	
	^PromptResponse 
			cost: llmResponse first 
			nextPrompt: llmResponse second 
			toolsToExecute: llmResponse third! !


!CodingAgentToCheapLLMAdapter methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
shouldStopOn: prompt 
	
	^llm stopsOn: prompt! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgentToCheapLLMAdapter class' category: #'IS1-2c2026-2doParcial'!
CodingAgentToCheapLLMAdapter class
	instanceVariableNames: ''!

!CodingAgentToCheapLLMAdapter class methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
isFor: aLLM 
	
	^aLLM isKindOf: CheapLLM! !


!classDefinition: #CodingAgentToExpensiveLLMAdapter category: #'IS1-2c2026-2doParcial'!
CodingAgentToLLMAdapter subclass: #CodingAgentToExpensiveLLMAdapter
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!CodingAgentToExpensiveLLMAdapter methodsFor: 'prompting' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
prompt: prompt context: context tools: tools 
	
	llm prompt: prompt.
	llm context: context.
	llm toolNames: tools.
	llm run.
	
	^PromptResponse 
		cost: llm nextPromptCost 
		nextPrompt: llm nextPrompt 
		toolsToExecute: llm tools! !


!CodingAgentToExpensiveLLMAdapter methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
shouldStopOn: prompt 
	
	^llm hasToStopWith: prompt! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CodingAgentToExpensiveLLMAdapter class' category: #'IS1-2c2026-2doParcial'!
CodingAgentToExpensiveLLMAdapter class
	instanceVariableNames: ''!

!CodingAgentToExpensiveLLMAdapter class methodsFor: 'testing' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
isFor: aLLM 
	
	^aLLM isKindOf: ExpensiveLLM! !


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

!MCPServerTool class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
named: aName executing: aBlock 
	
	self assertNameIsNotBlanks: aName.
	
	^self new initializeNamed: aName executing: aBlock! !


!MCPServerTool class methodsFor: 'error descriptions' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
invalidNameErrorDescription
	
	^'Tool name cannot be empty'! !


!MCPServerTool class methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
assertNameIsNotBlanks: aName

	^ aName withBlanksTrimmed isEmpty ifTrue: [ self error: self invalidNameErrorDescription ]! !


!classDefinition: #PromptResponse category: #'IS1-2c2026-2doParcial'!
Object subclass: #PromptResponse
	instanceVariableNames: 'cost nextPrompt toolsToExecute'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'IS1-2c2026-2doParcial'!

!PromptResponse methodsFor: 'initialization' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
initializeCost: aCost nextPrompt: aNextPrompt toolsToExecute: aToolsToExecute 
	
	cost := aCost.
	nextPrompt := aNextPrompt.
	toolsToExecute := aToolsToExecute! !


!PromptResponse methodsFor: 'accessing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
cost
	
	^cost! !

!PromptResponse methodsFor: 'accessing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
nextPrompt
	
	^nextPrompt! !

!PromptResponse methodsFor: 'accessing' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
toolsToExecute
	
	^toolsToExecute! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'PromptResponse class' category: #'IS1-2c2026-2doParcial'!
PromptResponse class
	instanceVariableNames: ''!

!PromptResponse class methodsFor: 'instance creation' stamp: 'HAW 19/Nov/2026, 8:28:44 pm (UTC)'!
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

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 20/Nov/2026, 1:51:20 am (UTC)'!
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

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 20/Nov/2026, 1:53:47 am (UTC)'!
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

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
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

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:29:36 pm (UTC)'!
test12_CanPromptToExpensiveLLM

	| agent llm evaluateTool smallalktMCPServer evaluateToolExecuted |
	
	llm := ExpensiveLLM answers: (Array with: 'continue' with: nil) toolsToExecute: (Array with: 'Smalltalk/evaluate' with: '').
	evaluateToolExecuted := false.
	evaluateTool := MCPServerTool named: 'evaluate' executing: [ :prompt | evaluateToolExecuted := true ].
	smallalktMCPServer := CodingAgentMCPServer named: 'Smalltalk' withTools: (Array with: evaluateTool).
	agent := CodingAgent 
		budgetOf: 10*dollar 
		mcpServer: (Array with: smallalktMCPServer)
		using: llm.
	
	agent prompt: 'hello'.
	
	self 
		assertBudgetOf: agent 
		is: 10*dollar 
		- ((llm costOfPrompt: 'hello') + (llm costOfContext: '') + (llm costOfTools: 'Smalltalk/evaluate')) 
		- (llm costOfPrompt: 'continue') - (llm costOfContext: 'hello') - (llm costOfTools: 'Smalltalk/evaluate').
	self assert: evaluateToolExecuted! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
test13_ToolNameCannotBeEmpty

	self 
		should: [ MCPServerTool named: '' executing: [ :prompt | ] ]
		raise: Error
		withMessageText: MCPServerTool invalidNameErrorDescription! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
test14_ToolNameCannotBeBlanks

	self 
		should: [ MCPServerTool named: ' ' executing: [ :prompt | ] ]
		raise: Error
		withMessageText: MCPServerTool invalidNameErrorDescription! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
test15_MCPServerNameCannotBeBlanks

	self 
		should: [ CodingAgentMCPServer  named: ' ' withTools: (Array with: (MCPServerTool named: 'something' executing: [:prompt| ] )) ]
		raise: Error
		withMessageText: CodingAgentMCPServer invalidNameErrorDescription! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
test16_MCPServerToolsCannotBeEmpty

	self 
		should: [ CodingAgentMCPServer  named: 'Smalltalk' withTools: #() ]
		raise: Error
		withMessageText: CodingAgentMCPServer mcpServerMustHaveToolsErrorDescription! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:30:00 pm (UTC)'!
test17_ToolsMustBeUniqueForAnMCPServer

	| evaluateTool |
	
	evaluateTool := MCPServerTool named: 'evalaute' executing: [:prompt | ].
	self 
		should: [ CodingAgentMCPServer  named: 'Smalltalk' withTools: (Array with: evaluateTool with: evaluateTool) ]
		raise: Error
		withMessageText: CodingAgentMCPServer toolNamesMustBeUniqueErrorDescription! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 19/Nov/2026, 8:30:01 pm (UTC)'!
test18_MCPServerMustBeUniqueForACodingAgent

	| evaluateTool mcpServer |
	
	evaluateTool := MCPServerTool named: 'evalaute' executing: [:prompt | ].
	mcpServer :=  CodingAgentMCPServer  named: 'Smalltalk' withTools: (Array with: evaluateTool).
	self 
		should: [ CodingAgent 
				budgetOf: 10*dollar 
				mcpServer: (Array with: mcpServer with: mcpServer) 
				using: (AffordableLLM answers: #())]
		raise: Error
		withMessageText: CodingAgent mcpServerNamesMustBeUniqueErrorDescription! !


!AgenticCodeTest methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
assertBudgetOf: agent is: anExpectedBudget

	self assert: (agent budget - anExpectedBudget) abs < (0.001*dollar)! !
