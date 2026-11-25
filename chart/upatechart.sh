#!/bin/bash

agentname=$1

if [ ! $# -eq 1 ]; then
	echo "please enter the name of the agent"
fi

mv hackathonmodule/ $agentname

sed -i 's/hackathonmodule/'$agentname'/g' $agentname/Chart.yaml
sed -i 's/hackathonmodule/'$agentname'/g' $agentname/templates/_helpers.tpl
sed -i 's/hackathonmodule/'$agentname'/g' $agentname/templates/hackathonmodulecomponent1.yaml
mv $agentname/templates/hackathonmodulecomponent1.yaml $agentname/templates/$(agentname)component1.yaml
