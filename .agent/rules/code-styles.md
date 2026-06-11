---
trigger: always_on
---

- Private members should be prefixed with an underscore
- Never leave empty lines after the last line of code in a file
    example: 
    ```
    #start of file
    _the last line of code in the file_
    
    #end of file 
    ```

- The members of a class should be always ordered in the following order
    1. Private const fields
    2. Private fields
    3. Non-Private fields
    4. Initializers
    5. Private computed properties
    6. Non-Private computed properties
    7. Non-Private functions
    8. Private functions 
- Nested members should be declared in extensions at the bottom of the file
- Never use MARK comments
- Never return in line when evaluating conditions
    example bad: 
    
    ```
    guard condition else { return }
    ```
    example good:
    ``` 
    guard condition else { 
        return 
    }
    ```