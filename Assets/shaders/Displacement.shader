Shader "Custom/DisplacementShader"
{
	Properties
	{
		_MainTex("Texture", 2D) = "white" {}
		_Color("Color", Color) = (1, 1, 1, 1)
		_Amount("Amount", Range(0,.3)) = .3
		_DisplacementTexture("Displacement Texture", 2D) = "white" {}
	}
	
	SubShader
	 {
		Pass
		{
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
 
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
				float3 normal : TEXCOORD1;
				float disValue: value;
			};
			CBUFFER_START(MyRarelyUpdatedVariables)
			float disValue;
			CBUFFER_END
			float value;
			sampler2D _MainTex;
			float4 _Color;
			float _Amount;
			sampler2D _DisplacementTexture;
			v2f vert(appdata v)
			{
				v2f o;
				o.vertex = UnityObjectToClipPos(v.vertex);
				value = sin(_Time.y * 15) * _Amount; 
				o.vertex.xyz += v.normal * value * tex2Dlod(_DisplacementTexture, o.vertex).r;
				o.uv = v.uv; //passes the uv from the mesh info (in the vertex shader) to the data that'll be given to the pixel shader
				o.normal = v.normal; //passes the normal from the mesh info (in the vertex shader) to the data that'll be given to the pixel shader
				o.disValue = value;
				return o;
			}
 
			fixed4 frag(v2f i) : SV_Target
			{
				return tex2D(_MainTex, i.uv) * _Color + i.disValue; //returns the color, "sampled"/calculated from the texture
			}
 
			ENDCG
		}
	 }
}