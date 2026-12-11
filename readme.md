
All files (README, scripts, data, results,...) are located within the ```simulation_evo_evo``` folder inside repository. 

To run scripts, there are two options:

(1) **Navigate to the project folder first(```simulation_eco_evo```)**  by running the following command from the project root
 
```bash
cd simulation_eco_evo
```

Then run scripts as described in the README (using source in an R environment)

(2) **Run the scripts from the project root**:    
Follow the instructions in the README, but add ```simulation_eco_evo/``` to the file paths. For example:
```R
source("code/part3.R")
``` 
becomes:
```R
source("simulation_eco_evo/part3.R")
```

**Note on repository structure**: When creating the repository I accidentally introduced an additional nested folder to it (simulation_eco_evo). Although I could have moved all its contents to the repository root, doing so could would probably have disrupted Git tracking and the existing commit history. As this history was crucial for the development diaries, I decided to keep the existing structure.

