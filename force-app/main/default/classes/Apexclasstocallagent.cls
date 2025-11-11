public without sharing class Apexclasstocallagent {
	private final static String AGENT_AI_ACTION = 'generateAiAgentResponse';
	@TestVisible private static Boolean forceException = false;

	// --- THIS IS THE NEW SECTION FOR FLOW ---

	/**
	 * 1. Define the Input variables from Flow
	 * This "inner class" tells Flow what variables it can send IN.
	 */
	public class FlowInput {
		@InvocableVariable(label='Agent API Name' description='The API Name of the agent to call.' required=true)
		public String agentName;

		@InvocableVariable(label='User Message' description='The message to send to the agent.' required=true)
		public String userMessage;
	}

	/**
	 * 2. Define the Output variables for Flow
	 * This "inner class" tells Flow what variables it can get OUT.
	 */
	public class FlowOutput {
		@InvocableVariable(label='Agent Response' description='The response from the AI agent.')
		public String agentResponse;
	}

	/**
	 * 3. The Invocable Method
	 * This is the "Action" you will see inside Flow Builder.
	 * It takes the inputs, calls your original logic, and returns the outputs.
	 */
	@InvocableMethod(label='Call AI Agent' description='Invokes an AI Agent and returns the response.')
	public static List<FlowOutput> callAgentFromFlow(List<FlowInput> inputs) {
		
		// Create a list to hold the results
		List<FlowOutput> outputs = new List<FlowOutput>();

		// Loop through the requests (Flows can send batches)
		for(FlowInput input : inputs) {
			// Call your ORIGINAL logic using the inputs from Flow
			String response = callAgent(input.agentName, input.userMessage);

			// Create a new output object
			FlowOutput output = new FlowOutput();
			output.agentResponse = response;
			
			// Add the result to the list of outputs
			outputs.add(output);
		}
		
		return outputs;
	}

	// --- THIS IS YOUR ORIGINAL METHOD ---
	// Our new Flow method calls this one.
	public static String callAgent(String agentName, String userMessage) {
		String outputMsg = '';
		try {
			Invocable.Action action = Invocable.Action.createCustomAction(AGENT_AI_ACTION, agentName);
			action.setInvocationParameter('userMessage', userMessage);

			List<Invocable.Action.Result> results = action.invoke();
			Invocable.Action.Result result = results[0];
			if (result.isSuccess()) {
				outputMsg = (String) result.getOutputParameters().get('agentResponse');
			} else {
				outputMsg = 'Error: ' + result.getErrors();
				}
			if(forceException && Test.isRunningTest()) {
					throw new StringException('Exception forced');
				}
	
				} catch (Exception e) {
						outputMsg = 'Error: ' + e.getMessage();
					}
			return outputMsg;
		}
}