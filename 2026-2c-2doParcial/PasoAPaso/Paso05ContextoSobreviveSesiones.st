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


!CodingAgent methodsFor: 'prompting' stamp: 'HAW 19/Nov/2026, 8:27:35 pm (UTC)'!
prompt: aPrompt

	| response currentPrompt |
	
	currentPrompt := aPrompt.
	
	[ self assertHasBudget.
	
	response := llm prompt: (Array with: currentPrompt with: context with: '').
	budget := budget - response first.
	context := context, currentPrompt.
	
	currentPrompt := response second.
	llm stopsOn: currentPrompt ] whileFalse! !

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


!AgenticCodeTest methodsFor: 'assertions' stamp: 'HAW 19/Nov/2026, 8:27:07 pm (UTC)'!
assertBudgetOf: agent is: anExpectedBudget

	self assert: (agent budget - anExpectedBudget) abs < (0.001*dollar)! !
