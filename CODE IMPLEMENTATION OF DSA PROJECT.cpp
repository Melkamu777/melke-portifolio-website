#include <iostream>
#include <stack>
#include <string>
#include <cctype>
using namespace std;
// Check Operator
bool isOperator(char c)
{
return c=='+' || c=='-' ||
c=='*' || c=='/' ||
c=='%' || c=='^';
}
// Operator Precedence
int precedence(char op)
{
switch(op)
{
case '+':
case '-':
return 1;
case '*':case '/':
case '%':
return 2;
case '^':
return 3;
default:
return 0;
}
}
// Custom Power Function
int power(int base, int exp)
{
int result = 1;
for(int i=0; i<exp; i++)
{
result *= base;
}
return result;
}// Check Balanced Parentheses
bool isBalanced(string expr)
{
stack<char> st;
for(int i=0; i<expr.length(); i++)
{
char c = expr[i];
if(c=='(')
{
st.push(c);
}
else if(c==')')
{
if(st.empty())
{
return false;
}
st.pop();
}
}
return st.empty();}
// Infix to Postfix Conversion
string infixToPostfix(string infix)
{
stack<char> st;
string postfix = "";
for(int i=0; i<infix.length(); i++)
{
char c = infix[i];
// Ignore spaces
if(c==' ')
{
continue;
}
// Multi-digit number
if(isdigit(c))
{
while(i<infix.length() &&
isdigit(infix[i]))
{
postfix += infix[i];i++;
}
postfix += ' ';
i--;
}
else if(c=='(')
{
st.push(c);
}
else if(c==')')
{
while(!st.empty() &&
st.top()!='(')
{
postfix += st.top();
postfix += ' ';
st.pop();
}
if(!st.empty())
{
st.pop();}
}
else if(isOperator(c))
{
while(!st.empty() &&
st.top()!='(' &&
(precedence(st.top()) > precedence(c) ||
(precedence(st.top()) == precedence(c)
&& c!='^')))
{
postfix += st.top();
postfix += ' ';
st.pop();
}
st.push(c);
}
else
{
cout << "Invalid Character Found!" << endl;
return "";
}
}while(!st.empty())
{
postfix += st.top();
postfix += ' ';
st.pop();
}
return postfix;
}
// Evaluate Postfix Expression
int evaluatePostfix(string postfix)
{
stack<int> st;
for(int i=0; i<postfix.length(); i++)
{
if(postfix[i]==' ')
{
continue;
}
if(isdigit(postfix[i]))
{int num = 0;
while(i<postfix.length() &&
isdigit(postfix[i]))
{
num = num*10 +
(postfix[i]-'0');
i++;
}
st.push(num);
}
else if(isOperator(postfix[i]))
{
if(st.size() < 2)
{
cout << "Invalid Expression!" << endl;
return -1;
}
int val2 = st.top();
st.pop();
int val1 = st.top();st.pop();
switch(postfix[i])
{
case '+':
st.push(val1 + val2);
break;
case '-':
st.push(val1- val2);
break;
case '*':
st.push(val1 * val2);
break;
case '/':
if(val2 == 0)
{
cout << "Division By Zero!" << endl;
return -1;
}
st.push(val1 / val2);
break;case '%':
if(val2 == 0)
{
cout << "Modulus By Zero!" << endl;
return -1;
}
st.push(val1 % val2);
break;
case '^':
st.push(power(val1, val2));
break;
}
}
}
if(st.size() != 1)
{
cout << "Invalid Expression!" << endl;
return -1;
}
return st.top();
}// Main Function
int main()
{
string infix;
cout << " " << endl;
cout << " EXPRESSION EVALUATION CALCULATOR" << endl;
cout << " " << endl;
cout << "Supported Operators: + - * / % ^" << endl;
cout << "\nEnter Infix Expression: ";
getline(cin, infix);
if(infix.empty())
{
cout << "Expression Cannot Be Empty!" << endl;
return 0;
}
if(!isBalanced(infix))
{
cout << "Unbalanced Parentheses!" << endl;
return 0;
}string postfix = infixToPostfix(infix);
if(postfix == "")
{
return 0;
}
cout << "\nPostfix Expression: "
<< postfix << endl;
int result = evaluatePostfix(postfix);
if(result != -1)
{
cout << "Result = "
<< result << endl;
}
return 0;
}
