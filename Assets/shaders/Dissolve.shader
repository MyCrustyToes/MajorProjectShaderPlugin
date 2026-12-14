Shader "Custom/DissolveShader"
{
	Properties
	{
		_Color ("Color", Color) = (1,1,1,1)
		_MainTex ("Albedo (RGB)", 2D) = "white" {}
		_Glossiness ("Smoothness", Range(0,1)) = 0.5
		_Metallic ("Metallic", Range(0,1)) = 0.0
		_DissolveAmount("Dissolve Amount", Range(0,1)) = 0
		_DissolveTexture("Dissolve Texture", 2D) = "white" {}
	}
	
	SubShader
	 {
		Pass
		{
		Tags { "RenderType"="Opaque" "RenderPipeline" = "UniversalPipeline" }
		LOD 200
		Cull Off 
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			#pragma target 4.0
			#include "UnityCG.cginc" //to be explained in the future
			struct appdata
			{
				float4 vertex : POSITION;
				float2 uv : TEXCOORD0;
				float3 normal : NORMAL;
			};
 
			struct v2f
			{
				float4 vertex : SV_POSITION;
				float2 uv : TEXCOORD0;
				float3 normal : NORMAL;
				float disValue: value;
			};
			CBUFFER_START(MyRarelyUpdatedVariables)
			float disValue;
			CBUFFER_END
			float _Glossiness;
			float _Metallic;
			sampler2D _MainTex;
			float4 _Color;
			float _DissolveAmount;
			sampler2D _DissolveTexture;
			float value;
			v2f vert(appdata v)
			{
				v2f o;
				o.vertex = UnityObjectToClipPos(v.vertex);
				o.uv = v.uv; //passes the uv from the mesh info (in the vertex shader) to the data that'll be given to the pixel shader
				o.normal = v.normal; //passes the normal from the mesh info (in the vertex shader) to the data that'll be given to the pixel shader
				o.disValue = value;
				return o;
			}
 
			fixed4 frag(v2f i) : SV_Target
			{
				float4 metallicColor = lerp(_Color,float4(1,1,1,1), _Metallic);
				float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);
				float4 ambient = dot(i.normal, lightDir) * metallicColor;
				float4 dissolve_value = tex2D(_DissolveTexture, i.uv).r;
				clip(dissolve_value - _DissolveAmount);
				return tex2D(_MainTex, i.uv) * ambient; //returns the color, "sampled"/calculated from the texture
			}
 
			ENDCG
		}
	 }
}